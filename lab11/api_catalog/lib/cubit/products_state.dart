import '../models/product.dart';

sealed class ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  ProductsLoaded(this.products, {required this.total});
  final List<Product> products;
  final int total;

  bool get hasMore => products.length < total;
}

class ProductsError extends ProductsState {
  ProductsError(this.message);
  final String message;
}
