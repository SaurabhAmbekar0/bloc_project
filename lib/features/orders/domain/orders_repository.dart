import 'order_entity.dart';

abstract class OrdersRepository {
  Future<OrdersPage> getOrders({required int limit, required int skip});
}
