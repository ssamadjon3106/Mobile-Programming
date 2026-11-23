// test/models_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/models/product.dart';
import 'package:test/test.dart';

void main() {
  group('Product Model', () {
    test('loads and parses product.json correctly', () {
      final json = jsonDecode(
        File('test/fixtures/product.json').readAsStringSync(),
      ) as Map<String, dynamic>;

      final product = Product.fromJson(json);

      // Assert at least four values
      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.price, isA<double>());
      expect(product.price, 9.99);
      expect(product.tags, containsAll(['beauty', 'mascara']));
      expect(product.reviews.length, 3);
      expect(product.reviews[0].reviewerName, 'Eleanor Collins');
      expect(product.reviews[1].comment, 'Very satisfied!');
      expect(product.reviews[2].rating, 5);
    });

    test('handles missing brand and tags gracefully', () {
      // Hand-written map without brand and tags
      final json = <String, dynamic>{
        'id': 42,
        'title': 'Test Product',
        'price': 19.99,
        'rating': 4.5,
        'thumbnail': 'https://example.com/thumb.png',
        'dimensions': {'width': 10.0, 'height': 20.0, 'depth': 5.0},
        // brand is intentionally omitted → will be null
        // tags is intentionally omitted → will default to empty list
      };

      final product = Product.fromJson(json);

      // brand is nullable—should be null when missing
      expect(product.brand, isNull);

      // tags defaults to empty list when missing from JSON
      // This prevents crashes and provides sensible default behavior
      expect(product.tags, isEmpty);
    });
  });
}
