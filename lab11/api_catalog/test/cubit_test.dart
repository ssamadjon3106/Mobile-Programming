import 'package:api_catalog/cubit/details_cubit.dart';
import 'package:api_catalog/cubit/details_state.dart';
import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/cubit/products_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:api_catalog/models/product.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('ProductsCubit', () {
    test('initial state is ProductsLoading', () {
      final api = ProductApi(client: MockClient((_) async => http.Response('', 200)));
      final cubit = ProductsCubit(api);
      expect(cubit.state, isA<ProductsLoading>());
    });

    blocTest<ProductsCubit, ProductsState>(
      'load emits [ProductsLoading, ProductsLoaded]',
      build: () {
        final api = ProductApi(
          client: MockClient(
            (_) async => http.Response(
              '''{"products": [{"id": 1, "title": "Test", "price": 9.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 100, "skip": 0, "limit": 20}''',
              200,
            ),
          ),
        );
        return ProductsCubit(api);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProductsLoading>(),
        isA<ProductsLoaded>()
            .having((s) => s.products.length, 'length', 1)
            .having((s) => s.total, 'total', 100),
      ],
    );

    blocTest<ProductsCubit, ProductsState>(
      'load on failure emits [ProductsLoading, ProductsError]',
      build: () {
        final api = ProductApi(
          client: MockClient((_) async => http.Response('Not found', 404)),
        );
        return ProductsCubit(api);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProductsLoading>(),
        isA<ProductsError>(),
      ],
    );

    blocTest<ProductsCubit, ProductsState>(
      'loadMore appends products when hasMore is true',
      build: () {
        int callCount = 0;
        final api = ProductApi(
          client: MockClient((_) async {
            callCount++;
            if (callCount == 1) {
              return http.Response(
                '''{"products": [{"id": 1, "title": "P1", "price": 9.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 100, "skip": 0, "limit": 20}''',
                200,
              );
            } else {
              return http.Response(
                '''{"products": [{"id": 2, "title": "P2", "price": 19.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 100, "skip": 20, "limit": 20}''',
                200,
              );
            }
          }),
        );
        return ProductsCubit(api);
      },
      seed: () => ProductsLoaded(
        [
          const Product(
            id: 1,
            title: 'P1',
            price: 9.99,
            rating: 4.5,
            tags: [],
            thumbnail: 't',
            dimensions: Dimensions(width: 1, height: 1, depth: 1),
            reviews: [],
          )
        ],
        total: 100,
      ),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        isA<ProductsLoaded>()
            .having((s) => s.products.length, 'length', 2)
            .having((s) => s.total, 'total', 100),
      ],
    );
  });

  group('DetailsCubit', () {
    blocTest<DetailsCubit, DetailsState>(
      'load emits [DetailsLoading, DetailsLoaded]',
      build: () {
        final api = ProductApi(
          client: MockClient(
            (_) async => http.Response(
              '''{"id": 1, "title": "Test Product", "price": 19.99, "rating": 4.5, "tags": [], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}''',
              200,
            ),
          ),
        );
        return DetailsCubit(api);
      },
      act: (cubit) => cubit.load(1),
      expect: () => [
        isA<DetailsLoading>(),
        isA<DetailsLoaded>()
            .having((s) => s.product.title, 'title', 'Test Product'),
      ],
    );

    blocTest<DetailsCubit, DetailsState>(
      'load on failure emits [DetailsLoading, DetailsError]',
      build: () {
        final api = ProductApi(
          client: MockClient((_) async => http.Response('Not found', 404)),
        );
        return DetailsCubit(api);
      },
      act: (cubit) => cubit.load(99999),
      expect: () => [
        isA<DetailsLoading>(),
        isA<DetailsError>(),
      ],
    );
  });
}
