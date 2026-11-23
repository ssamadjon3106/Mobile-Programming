import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('SearchBloc', () {
    test('initial state is SearchIdle', () {
      final api = SearchBloc(ProductApi(client: MockClient((_) async => http.Response('', 200))));
      expect(api.state, isA<SearchIdle>());
    });

    blocTest<SearchBloc, SearchState>(
      'SearchSubmitted with phone emits [SearchLoading, SearchResult]',
      build: () {
        final api = ProductApi(
          client: MockClient(
            (_) async => http.Response(
              '''{"products": [{"id": 1, "title": "iPhone", "price": 999, "rating": 4.8, "tags": ["phone"], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 5, "skip": 0, "limit": 30}''',
              200,
            ),
          ),
        );
        return SearchBloc(api);
      },
      act: (bloc) => bloc.add(SearchSubmitted('phone')),
      expect: () => [
        isA<SearchLoading>(),
        isA<SearchResult>()
            .having((s) => s.products.length, 'length', 1)
            .having((s) => s.products[0].title, 'title', 'iPhone'),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'SearchSubmitted with laptop gives loading then results',
      build: () {
        final api = ProductApi(
          client: MockClient(
            (_) async => http.Response(
              '''{"products": [{"id": 1, "title": "Laptop", "price": 1200, "rating": 4.5, "tags": ["laptop"], "thumbnail": "t", "dimensions": {"width": 1, "height": 1, "depth": 1}, "reviews": []}], "total": 1, "skip": 0, "limit": 30}''',
              200,
            ),
          ),
        );
        return SearchBloc(api);
      },
      act: (bloc) => bloc.add(SearchSubmitted('laptop')),
      expect: () => [
        isA<SearchLoading>(),
        isA<SearchResult>(),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'SearchCleared emits SearchIdle',
      build: () {
        final api = SearchBloc(ProductApi(client: MockClient((_) async => http.Response('', 200))));
        return api;
      },
      act: (bloc) => bloc.add(SearchCleared()),
      expect: () => [isA<SearchIdle>()],
    );

    blocTest<SearchBloc, SearchState>(
      'SearchSubmitted with empty query emits SearchIdle',
      build: () {
        final api = SearchBloc(ProductApi(client: MockClient((_) async => http.Response('', 200))));
        return api;
      },
      act: (bloc) => bloc.add(SearchSubmitted('')),
      expect: () => [isA<SearchIdle>()],
    );

    blocTest<SearchBloc, SearchState>(
      'SearchSubmitted on error emits [SearchLoading, SearchError]',
      build: () {
        final api = ProductApi(
          client: MockClient((_) async => http.Response('Not found', 404)),
        );
        return SearchBloc(api);
      },
      act: (bloc) => bloc.add(SearchSubmitted('invalid')),
      expect: () => [
        isA<SearchLoading>(),
        isA<SearchError>(),
      ],
    );
  });
}
