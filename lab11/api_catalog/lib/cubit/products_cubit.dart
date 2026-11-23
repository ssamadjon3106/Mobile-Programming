import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/product_api.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(ProductsLoading());
  final ProductApi _api;

  Future<void> load() async {
    emit(ProductsLoading());
    try {
      final page = await _api.getProducts();
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      emit(ProductsError(e.message));
    }
  }

  Future<void> loadMore() async {
    final state = this.state;
    if (state is! ProductsLoaded || !state.hasMore) return;

    try {
      final page = await _api.getProducts(skip: state.products.length);
      emit(ProductsLoaded(
        [...state.products, ...page.products],
        total: page.total,
      ));
    } on ApiException catch (e) {
      emit(ProductsError(e.message));
    }
  }
}
