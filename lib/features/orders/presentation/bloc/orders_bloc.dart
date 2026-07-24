import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/orders_repository.dart';
import 'orders_event.dart';
import 'orders_state.dart';

const int _pageSize = 20;

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._repository) : super(const OrdersInitial()) {
    on<OrdersStarted>(_onStarted);
    on<OrdersLoadMore>(_onLoadMore);
    on<OrdersRefreshed>(_onRefreshed);
  }

  final OrdersRepository _repository;

  Future<void> _onStarted(
    OrdersStarted event,
    Emitter<OrdersState> emit,
  ) async {
    emit(const OrdersLoadingFirstPage());
    await _loadPage(skip: 0, previousItems: const [], emit: emit);
  }

  Future<void> _onLoadMore(
    OrdersLoadMore event,
    Emitter<OrdersState> emit,
  ) async {
    final current = state;
    // Guard: only load more from a "loaded" state, when not already
    // loading, and when more pages actually exist. This is what stops
    // duplicate/simultaneous requests from repeated scroll events.
    if (current is! OrdersLoaded) return;
    if (current.isLoadingMore || !current.hasMore) return;

    emit(current.copyWith(isLoadingMore: true));
    await _loadPage(
      skip: current.skip + current.limit,
      previousItems: current.items,
      emit: emit,
    );
  }

  Future<void> _onRefreshed(
    OrdersRefreshed event,
    Emitter<OrdersState> emit,
  ) async {
    await _loadPage(skip: 0, previousItems: const [], emit: emit);
  }

  Future<void> _loadPage({
    required int skip,
    required List<dynamic> previousItems,
    required Emitter<OrdersState> emit,
  }) async {
    try {
      final page = await _repository.getOrders(limit: _pageSize, skip: skip);
      final combined = [...previousItems.cast(), ...page.items];

      emit(OrdersLoaded(
        items: combined.cast(),
        hasMore: page.hasMore,
        skip: page.skip,
        limit: page.limit,
      ));
    } catch (e) {
      emit(OrdersError(
        message: _messageFor(e),
        previousItems: previousItems.cast(),
      ));
    }
  }

  String _messageFor(Object error) {
    // Kept simple/generic here; a DioException's response.statusCode /
    // message can be inspected for a more specific string if desired.
    return 'Something went wrong while loading orders. Please try again.';
  }
}
