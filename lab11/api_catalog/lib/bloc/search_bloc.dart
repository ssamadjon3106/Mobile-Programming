import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api) : super(SearchIdle()) {
    on<SearchSubmitted>(_onSubmitted);
    on<SearchCleared>(_onCleared);
  }

  final ProductApi _api;
  late SearchSubmitted _lastQuery;

  Future<void> _onSubmitted(SearchSubmitted event, Emitter<SearchState> emit) async {
    _lastQuery = event;
    if (event.query.isEmpty) {
      emit(SearchIdle());
      return;
    }

    emit(SearchLoading());
    try {
      final page = await _api.search(event.query);
      if (identical(_lastQuery, event)) {
        emit(SearchResult(page.products));
      }
    } on ApiException catch (e) {
      if (identical(_lastQuery, event)) {
        emit(SearchError(e.message));
      }
    }
  }

  Future<void> _onCleared(SearchCleared event, Emitter<SearchState> emit) async {
    emit(SearchIdle());
  }
}
