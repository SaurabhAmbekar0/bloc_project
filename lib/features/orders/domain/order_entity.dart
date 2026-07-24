import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.total,
    required this.discountedTotal,
    required this.totalProducts,
    required this.totalQuantity,
  });

  final int id;
  final num total;
  final num discountedTotal;
  final int totalProducts;
  final int totalQuantity;

  @override
  List<Object?> get props =>
      [id, total, discountedTotal, totalProducts, totalQuantity];
}

/// A single page of orders, plus enough metadata to know whether more
/// pages remain.
class OrdersPage extends Equatable {
  const OrdersPage({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<OrderEntity> items;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + limit < total;

  @override
  List<Object?> get props => [items, total, skip, limit];
}
