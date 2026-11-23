import 'dart:async';

import 'package:api_catalog/data/product_api.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('ProductApi', () {
    test('getProducts returns ProductPage with products', () async {
      final api = ProductApi(
        client: MockClient(
          (_) async => http.Response(
            '''{"products": [{"id": 1, "title": "Test", "price": 9.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 194, "skip": 0, "limit": 30}''',
            200,
          ),
        ),
      );

      final page = await api.getProducts();
      expect(page.total, 194);
      expect(page.products.length, 1);
      expect(page.products.first.title, 'Test');
    });

    test('getProduct returns a single product', () async {
      final api = ProductApi(
        client: MockClient(
          (_) async => http.Response(
            '''{"id": 1, "title": "Test Product", "price": 19.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}''',
            200,
          ),
        ),
      );

      final product = await api.getProduct(1);
      expect(product.id, 1);
      expect(product.title, 'Test Product');
      expect(product.price, 19.99);
    });

    test('status 404 throws ApiException', () async {
      final api = ProductApi(
        client: MockClient((_) async => http.Response('Not found', 404)),
      );

      expect(
        () => api.getProduct(99999),
        throwsA(isA<ApiException>()),
      );
    });

    test('timeout throws TimeoutException', () async {
      final api = ProductApi(
        client: MockClient(
          (_) async {
            await Future.delayed(const Duration(seconds: 20));
            return http.Response('', 200);
          },
        ),
      );

      expect(
        api.getProducts(),
        throwsA(isA<TimeoutException>()),
      );
    });

    test('search returns ProductPage with matching products', () async {
      final api = ProductApi(
        client: MockClient(
          (_) async => http.Response(
            '''{"products": [{"id": 1, "title": "iPhone", "price": 999, "rating": 4.8, "tags": ["phone"], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 5, "skip": 0, "limit": 30}''',
            200,
          ),
        ),
      );

      final page = await api.search('phone');
      expect(page.products.length, 1);
      expect(page.products.first.title, 'iPhone');
    });
  });
}
