import 'package:dio/dio.dart';

import 'models/order_model.dart';

class OrdersRemoteDataSource {
  OrdersRemoteDataSource(this._dio);

  final Dio _dio;

  /// GET /auth/carts?limit=&skip=
  /// The Authorization header is attached automatically by the shared
  /// Dio instance's interceptor — never set here.
  Future<OrdersPageModel> getOrders({
    required int limit,
    required int skip,
  }) async {
    final response = await _dio.get(
      '/auth/carts',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return OrdersPageModel.fromJson(response.data as Map<String, dynamic>);
  }
}
