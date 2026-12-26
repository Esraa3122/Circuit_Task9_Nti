"""Loopback-only demo API and launcher. No third-party Python dependencies."""
from contextlib import closing
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import hashlib
import hmac
import json
import re
import secrets
import shutil
import sqlite3
import subprocess
import sys
import threading
import time
import webbrowser

HERE = Path(__file__).resolve().parent
SOURCE = HERE.name == 'tool'
PROJECT = HERE.parent if SOURCE else HERE
WEB = PROJECT / 'build/web' if SOURCE else HERE / 'web'
ASSETS = PROJECT / 'assets' if SOURCE else WEB / 'assets/assets'
DB = Path.home() / '.circuit-demo' / 'shop.sqlite3'
HOST = '127.0.0.1'
PORT = 8766
CHROME_PORT = 8374


def digest(password, salt):
    return hashlib.pbkdf2_hmac('sha256', password.encode('utf-8'), salt, 600000)


class Shop:
    def __init__(self, path):
        self.path = path
        self.items = {p['_id']: p for p in json.loads((ASSETS / 'storefront/demo.json').read_text(encoding='utf8'))}
        self.sessions = {}
        self.lock = threading.Lock()
        path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        with closing(sqlite3.connect(path)) as db:
            db.executescript("""
            CREATE TABLE IF NOT EXISTS users(email TEXT PRIMARY KEY, name TEXT, salt BLOB, verifier BLOB);
            CREATE TABLE IF NOT EXISTS picks(email TEXT, product TEXT, kind TEXT, qty INTEGER,
                PRIMARY KEY(email, product, kind));
            """)

    def auth(self, db, signup, data):
        email, password = data.get('email'), data.get('password')
        if not isinstance(email, str) or not isinstance(password, str):
            return 400, {'message': 'Missing credentials'}
        email = email.strip().lower()
        if signup:
            name = data.get('name', '')
            for key, valid in (
                ('name', isinstance(name, str) and 3 <= len(name.strip()) <= 100),
                ('email', re.fullmatch(r'[^@\s]+@[^@\s]+[.][^@\s]+', email)),
                ('phone', re.fullmatch('01[0125][0-9]{8}', str(data.get('phone', '')))),
                ('password', len(password) >= 8),
                ('rePassword', password == data.get('rePassword')),
            ):
                if not valid:
                    return 400, {'errors': {'param': key}}
            salt = secrets.token_bytes(16)
            try:
                db.execute('INSERT INTO users VALUES(?,?,?,?)', (email, name.strip(), salt, digest(password, salt)))
            except sqlite3.IntegrityError:
                return 409, {'message': 'Already registered'}
        else:
            row = db.execute('SELECT name,salt,verifier FROM users WHERE email=?', (email,)).fetchone()
            if not row or not hmac.compare_digest(row[2], digest(password, row[1])):
                return 401, {'message': 'Incorrect credentials'}
            name = row[0]
        token = secrets.token_urlsafe(32)
        with self.lock:
            self.sessions[token] = (email, time.monotonic() + 12 * 3600)
        return 201 if signup else 200, {'message': 'success', 'user': {'name': name, 'email': email}, 'token': token}

    def route(self, method, path, data, token):
        if method == 'GET' and path == '/api/v1/products':
            return 200, {'metadata': {'numberOfPages': 1}, 'data': list(self.items.values())}
        with closing(sqlite3.connect(self.path)) as db, db:
            if method == 'POST' and path in ('/api/v1/auth/signup', '/api/v1/auth/signin'):
                return self.auth(db, path.endswith('/signup'), data)
            with self.lock:
                owner, expiry = self.sessions.get(token, (None, 0))
            if not owner or expiry <= time.monotonic():
                return 401, {'message': 'Sign in'}
            match = re.fullmatch(r'/api/(v1/wishlist|v2/cart)(?:/([a-f0-9]{24}))?', path)
            if not match:
                return 404, {}
            kind, item = match.groups()
            wish = kind == 'v1/wishlist'
            db.execute('BEGIN IMMEDIATE')
            if method == 'POST' and item is None:
                item = data.get('productId')
                if not isinstance(item, str) or item not in self.items:
                    return 404, {}
                db.execute('INSERT OR IGNORE INTO picks VALUES(?,?,?,1)', (owner, item, kind))
            elif method == 'PUT' and item in self.items and not wish:
                count = data.get('count')
                if type(count) is not int or not 1 <= count <= self.items[item]['quantity']:
                    return 400, {}
                if not db.execute('UPDATE picks SET qty=? WHERE email=? AND product=? AND kind=?',
                                  (count, owner, item, kind)).rowcount:
                    return 404, {}
            elif method == 'DELETE' and item:
                db.execute('DELETE FROM picks WHERE email=? AND kind=? AND product=?', (owner, kind, item))
            elif method == 'DELETE' and not wish:
                db.execute('DELETE FROM picks WHERE email=? AND kind=?', (owner, kind))
            elif method != 'GET' or item:
                return 405, {}
            rows = [(pid, qty) for pid, qty in db.execute(
                'SELECT product,qty FROM picks WHERE email=? AND kind=? ORDER BY rowid', (owner, kind))
                if pid in self.items]
            if wish:
                result = [self.items[i] if method == 'GET' else i for i, _ in rows]
            else:
                result = {'products': [{'product': self.items[i], 'count': q, 'price': self.items[i]['price']}
                                       for i, q in rows]}
            return 200, {'status': 'success', 'data': result}


class Handler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def end_headers(self):
        if self.headers.get('Origin') == self.server.origin:
            self.send_header('Access-Control-Allow-Origin', self.server.origin)
            self.send_header('Access-Control-Allow-Headers', 'Content-Type, Token, X-Circuit-Demo')
            self.send_header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
        self.send_header('Cache-Control', 'no-store')
        self.send_header('X-Frame-Options', 'DENY')
        self.send_header('X-Content-Type-Options', 'nosniff')
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(204 if self.headers.get('Origin') == self.server.origin else 403)
        self.end_headers()

    def do_GET(self):
        if self.path.startswith('/api/'):
            self.api()
        elif self.server.static:
            super().do_GET()
        else:
            self.send_error(404)

    def do_HEAD(self):
        self.send_error(405)

    def api(self):
        if (self.headers.get('Host') != f'{HOST}:{self.server.server_port}' or
                self.headers.get('Origin', self.server.origin) != self.server.origin or
                self.headers.get('X-Circuit-Demo') != '1'):
            return self.reply(403, {})
        try:
            body = {}
            if self.command in ('POST', 'PUT'):
                length = int(self.headers.get('Content-Length', 0))
                if not 0 < length <= 8192 or self.headers.get_content_type() != 'application/json':
                    return self.reply(400, {})
                body = json.loads(self.rfile.read(length))
                if not isinstance(body, dict):
                    return self.reply(400, {})
            result = self.server.shop.route(self.command, self.path.partition('?')[0], body, self.headers.get('token'))
        except (ValueError, RecursionError):
            result = 400, {}
        except sqlite3.Error:
            result = 503, {}
        self.reply(*result)

    do_POST = do_PUT = do_DELETE = api

    def reply(self, status, data):
        raw = json.dumps(data).encode('utf-8')
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)


def server(debug=False, database=DB, port=PORT):
    httpd = ThreadingHTTPServer((HOST, port), partial(Handler, directory=str(WEB)))
    httpd.origin = f'http://{HOST}:{CHROME_PORT if debug else httpd.server_port}'
    httpd.static = not debug
    httpd.shop = Shop(database)
    return httpd


def main():
    debug = '--flutter' in sys.argv
    if debug and not shutil.which('flutter'):
        raise SystemExit('Flutter was not found on PATH. Use the packaged Web demo instead.')
    if not debug and not (WEB / 'index.html').exists():
        raise SystemExit('Extract the Web demo or use python tool/demo.py --flutter.')
    try:
        api = server(debug)
    except OSError as e:
        raise SystemExit(f'Cannot start the demo. Close older demo windows and retry. {e}')
    with api:
        print('Circuit local demo. Use a separate test account. Ctrl+C to stop.', flush=True)
        if debug:
            threading.Thread(target=api.serve_forever, daemon=True).start()
            try:
                raise SystemExit(subprocess.call([shutil.which('flutter'), 'run', '-d', 'chrome',
                    '--web-hostname=127.0.0.1', f'--web-port={CHROME_PORT}', '--no-web-resources-cdn',
                    '--dart-define=CIRCUIT_LOCAL=true',
                    *(['--dart-define=DEVICE_PREVIEW=true'] if '--preview' in sys.argv else [])], cwd=PROJECT))
            finally:
                api.shutdown()
        else:
            print(api.origin, flush=True)
            webbrowser.open(api.origin)
            api.serve_forever()


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        pass
