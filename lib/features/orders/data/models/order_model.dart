import '../../domain/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.total,
    required super.discountedTotal,
    required super.totalProducts,
    required super.totalQuantity,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int,
      total: (json['total'] as num?) ?? 0,
      discountedTotal: (json['discountedTotal'] as num?) ?? 0,
      totalProducts: (json['totalProducts'] as int?) ?? 0,
      totalQuantity: (json['totalQuantity'] as int?) ?? 0,
    );
  }
}

class OrdersPageModel {
  const OrdersPageModel({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<OrderModel> items;
  final int total;
  final int skip;
  final int limit;

  factory OrdersPageModel.fromJson(Map<String, dynamic> json) {
    final cartsJson = json['carts'] as List<dynamic>? ?? const [];
    return OrdersPageModel(
      items: cartsJson
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? 0,
      skip: json['skip'] as int? ?? 0,
      limit: json['limit'] as int? ?? 0,
    );
  }

  OrdersPage toEntity() => OrdersPage(
        items: items,
        total: total,
        skip: skip,
        limit: limit,
      );
}
