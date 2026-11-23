import '../models/product.dart';

sealed class SearchState {}

class SearchIdle extends SearchState {}

class SearchLoading extends SearchState {}

class SearchResult extends SearchState {
  SearchResult(this.products);
  final List<Product> products;

  bool get isEmpty => products.isEmpty;
}

class SearchError extends SearchState {
  SearchError(this.message);
  final String message;
}
