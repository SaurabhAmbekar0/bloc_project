import '../domain/order_entity.dart';
import '../domain/orders_repository.dart';
import 'orders_remote_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Future<OrdersPage> getOrders({
    required int limit,
    required int skip,
  }) async {
    final pageModel =
        await _remoteDataSource.getOrders(limit: limit, skip: skip);
    return pageModel.toEntity();
  }
}
