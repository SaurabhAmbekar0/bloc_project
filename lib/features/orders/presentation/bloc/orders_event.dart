import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once when the screen opens — loads page 1.
class OrdersStarted extends OrdersEvent {
  const OrdersStarted();
}

/// Dispatched when the user scrolls near the bottom — loads the next page.
class OrdersLoadMore extends OrdersEvent {
  const OrdersLoadMore();
}

/// Pull-to-refresh — resets pagination back to page 1.
class OrdersRefreshed extends OrdersEvent {
  const OrdersRefreshed();
}
