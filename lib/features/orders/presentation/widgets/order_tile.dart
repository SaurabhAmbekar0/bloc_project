import 'package:flutter/material.dart';

import '../../domain/order_entity.dart';

class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text('#${order.id}')),
      title: Text('Order #${order.id}'),
      subtitle: Text(
        '${order.totalProducts} products · ${order.totalQuantity} items',
      ),
      trailing: Text(
        '\$${order.discountedTotal.toStringAsFixed(2)}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
