"""Local-only API checks, using a disposable database."""
import tempfile
import unittest
from pathlib import Path
from demo import Shop


class DemoTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / 'shop.db'
        self.shop = Shop(self.path)
        self.info = dict(email='shopper@example.test', name='Test Shopper', phone='01000000000',
                         password='Demo-only-512', rePassword='Demo-only-512')

    def request(self, method, path, token=None, **data):
        return self.shop.route(method, '/api/' + path, data, token)

    def signup(self):
        status, response = self.request('POST', 'v1/auth/signup', **self.info)
        self.assertEqual(status, 201)
        return response['token']

    def test_session_and_isolation(self):
        token = self.signup()
        self.assertEqual(self.request('POST', 'v1/auth/signup', **self.info)[0], 409)
        self.assertEqual(self.request('GET', 'v1/wishlist')[0], 401)
        self.assertEqual(self.request('GET', 'v2/cart', 'guest')[0], 401)
        first = next(iter(self.shop.items))
        self.request('POST', 'v1/wishlist', token, productId=first)
        self.request('POST', 'v2/cart', token, productId=first)
        self.shop = Shop(self.path)
        self.assertEqual(self.request('GET', 'v2/cart', token)[0], 401)
        self.assertEqual(self.request('POST', 'v1/auth/signin', email=self.info['email'], password='other')[0], 401)
        token = self.request('POST', 'v1/auth/signin', **self.info)[1]['token']
        self.assertEqual(self.request('GET', 'v1/wishlist', token)[1]['data'][0]['_id'], first)
        self.assertEqual(self.request('GET', 'v2/cart', token)[1]['data']['products'][0]['product']['_id'], first)
        self.info['email'] = 'another@example.test'
        t2 = self.signup()
        self.assertEqual(self.request('GET', 'v1/wishlist', t2)[1]['data'], [])
        self.assertEqual(self.request('GET', 'v2/cart', t2)[1]['data']['products'], [])
        self.assertNotIn(self.info['password'].encode(), self.path.read_bytes())
        self.assertNotIn(self.info['phone'].encode(), self.path.read_bytes())

    def test_full_catalog(self):
        token = self.signup()
        products = self.request('GET', 'v1/products')[1]['data']
        self.assertEqual(len(products), 9)
        for p in products:
            item = p['_id']
            self.assertIn(item, self.request('POST', 'v1/wishlist', token, productId=item)[1]['data'])
            self.assertNotIn(item, self.request('DELETE', 'v1/wishlist/'+item, token)[1]['data'])
            self.request('POST', 'v2/cart', token, productId=item)
            line = self.request('PUT', 'v2/cart/'+item, token, count=3)[1]['data']['products'][0]
            self.assertEqual(line['price'] * line['count'], 3 * p['price'])
            self.assertEqual(self.request('PUT', 'v2/cart/'+item, token, count=0)[0], 400)
            self.assertEqual(self.request('DELETE', 'v2/cart/'+item, token)[1]['data']['products'], [])
        for p in products:
            self.request('POST', 'v2/cart', token, productId=p['_id'])
        self.assertEqual(len(self.request('GET', 'v2/cart', token)[1]['data']['products']), 9)
        self.assertEqual(self.request('DELETE', 'v2/cart', token)[1]['data']['products'], [])


if __name__ == '__main__':
    unittest.main()
