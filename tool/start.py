"""Loopback-only Circuit demo. No external packages, request logs or disk sessions."""
from functools import partial
from http.client import HTTPException
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import re
import socket
import ssl
from urllib.error import HTTPError, URLError
from urllib.request import Request, build_opener, HTTPRedirectHandler
import webbrowser

HERE = Path(__file__).resolve().parent
ROOT = HERE / 'web' if (HERE / 'web').is_dir() else HERE.parent / 'build' / 'web'
STORE = 'https://ecommerce.routemisr.com'
LIMIT = 4 * 1024 * 1024
ITEM = '[0-9a-fA-F]{24}'
ROUTES = {
    'GET': r'/api/(v1/products\?limit=50&page=[1-9][0-9]{0,3}|v1/wishlist|v2/cart)',
    'POST': r'/api/(v1/auth/(signup|signin)|v1/wishlist|v2/cart)',
    'PUT': rf'/api/v2/cart/{ITEM}',
    'DELETE': rf'/api/(v1/wishlist/{ITEM}|v2/cart(/{ITEM})?)',
}


COVER = re.compile(r'/Route-Academy-products/[0-9]{10,16}-cover[.]jpeg')


def local_covers(value):
    if isinstance(value, list):
        for child in value:
            local_covers(child)
    elif isinstance(value, dict):
        image = value.get('imageCover')
        if isinstance(image, str) and image.startswith(STORE) and COVER.fullmatch(image[len(STORE):]):
            value['imageCover'] = image[len(STORE):]
        for child in value.values():
            local_covers(child)


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def request_store(method, path, token, data):
    headers = {'User-Agent': 'CircuitShopPreview/1.5', 'Accept': 'application/json'}
    if data is not None:
        headers['Content-Type'] = 'application/json'
    if token:
        headers['token'] = token
    req = Request(STORE + path, data=data, headers=headers, method=method)
    try:
        response = build_opener(NoRedirect).open(req, timeout=24)
    except HTTPError as exc:
        response = exc
    with response:
        status = response.status
        if 300 <= status < 400:
            return 502, {'circuitError': 'FORMAT'}
        raw = response.read(LIMIT + 1)
        if len(raw) <= LIMIT:
            try:
                payload = json.loads(raw)
                if isinstance(payload, dict):
                    return status, payload
            except (ValueError, RecursionError):
                pass
        return (status if status >= 400 else 502), {'circuitError': 'FORMAT'}


class Preview(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        self.send_header('X-Content-Type-Options', 'nosniff')
        self.send_header('X-Frame-Options', 'DENY')
        super().end_headers()

    def do_GET(self):
        if self.path.startswith('/api/'):
            self.api()
        elif COVER.fullmatch(self.path):
            self.cover()
        else:
            super().do_GET()

    def cover(self):
        if (self.headers.get('Host') != '127.0.0.1:' + str(self.server.server_port)
                or self.headers.get('Sec-Fetch-Site', 'same-origin') != 'same-origin'):
            return self.send_error(403)
        req = Request(STORE + self.path, headers={'User-Agent': 'CircuitShopPreview/1.5'})
        try:
            with build_opener(NoRedirect).open(req, timeout=18) as response:
                image = response.read(LIMIT + 1)
                if response.status != 200 or len(image) > LIMIT or not image.startswith(b'\xff\xd8'):
                    return self.send_error(502)
        except (OSError, HTTPException):
            return self.send_error(502)
        self.send_response(200)
        self.send_header('Content-Type', 'image/jpeg')
        self.send_header('Content-Length', str(len(image)))
        self.end_headers()
        self.wfile.write(image)

    def respond(self, status, body):
        result = json.dumps(body, ensure_ascii=True).encode('ascii')
        self.send_response(status)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(result)))
        self.end_headers()
        self.wfile.write(result)

    def api(self):
        host = '127.0.0.1:' + str(self.server.server_port)
        if (self.headers.get('Host') != host or
                self.headers.get('Origin', 'http://' + host) != 'http://' + host or
                self.headers.get('X-Circuit-Preview') != '1' or
                self.headers.get('Sec-Fetch-Site', 'same-origin') != 'same-origin'):
            return self.respond(403, {'circuitError': 'ORIGIN'})
        if not re.fullmatch(ROUTES[self.command], self.path):
            return self.respond(404, {'circuitError': 'PATH'})
        data = None
        if self.command in ('POST', 'PUT'):
            size = self.headers.get('Content-Length', '')
            if (not re.fullmatch('[0-9]{1,5}', size) or not 0 < int(size) <= 16384
                    or self.headers.get_content_type() != 'application/json'):
                return self.respond(400, {'circuitError': 'REQUEST'})
            data = self.rfile.read(int(size))
            try:
                if not isinstance(json.loads(data), dict):
                    raise ValueError
            except (ValueError, RecursionError):
                return self.respond(400, {'circuitError': 'REQUEST'})
        token = self.headers.get('token') if re.match(r'/api/(v1/wishlist|v2/cart)', self.path) else None
        try:
            status, result = request_store(self.command, self.path, token, data)
        except (URLError, OSError, HTTPException) as exc:
            cause = getattr(exc, 'reason', exc)
            code = 'UPSTREAM'
            if isinstance(cause, (TimeoutError, socket.timeout)):
                code = 'TIMEOUT'
            elif isinstance(cause, ssl.SSLError):
                code = 'TLS'
            elif isinstance(cause, socket.gaierror):
                code = 'DNS'
            status, result = 502, {'circuitError': code}
        if status == 200 and '/auth/' not in self.path:
            local_covers(result)
        self.respond(status, result)

    do_POST = do_PUT = do_DELETE = api


def serve():
    if not (ROOT / 'index.html').is_file():
        raise SystemExit('Extract the web archive or build the Flutter preview first.')
    try:
        server = ThreadingHTTPServer(('127.0.0.1', 8765), partial(Preview, directory=str(ROOT)))
    except OSError:
        raise SystemExit('Close any previous Circuit window with Ctrl+C, then start again.')
    with server:
        url = 'http://127.0.0.1:8765/'
        print('Circuit 1.5 at', url, '\nUse test data only. Keep this window open. Ctrl+C stops it.')
        webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == '__main__':
    serve()
