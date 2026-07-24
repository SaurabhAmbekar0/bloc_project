import 'package:equatable/equatable.dart';

import '../../../orders/domain/order_entity.dart';

abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

/// Before the first load has been triggered.
class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

/// First page loading — full-screen loader.
class OrdersLoadingFirstPage extends OrdersState {
  const OrdersLoadingFirstPage();
}

/// Items loaded (possibly zero — that's the empty state, rendered by the UI
/// when [items] is empty). [hasMore] drives whether further pages exist.
class OrdersLoaded extends OrdersState {
  const OrdersLoaded({
    required this.items,
    required this.hasMore,
    required this.skip,
    required this.limit,
    this.isLoadingMore = false,
  });

  final List<OrderEntity> items;
  final bool hasMore;
  final int skip;
  final int limit;
  final bool isLoadingMore;

  OrdersLoaded copyWith({
    List<OrderEntity>? items,
    bool? hasMore,
    int? skip,
    int? limit,
    bool? isLoadingMore,
  }) {
    return OrdersLoaded(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      skip: skip ?? this.skip,
      limit: limit ?? this.limit,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [items, hasMore, skip, limit, isLoadingMore];
}

/// First page (or a page) failed to load. [previousItems] lets the UI keep
/// showing already-loaded items with an inline retry if a *later* page fails.
class OrdersError extends OrdersState {
  const OrdersError({
    required this.message,
    this.previousItems = const [],
  });

  final String message;
  final List<OrderEntity> previousItems;

  @override
  List<Object?> get props => [message, previousItems];
}
