import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/service_locator.dart';
import '../../orders/presentation/bloc/orders_bloc.dart';
import 'bloc/orders_event.dart';
import 'bloc/orders_state.dart';
import '../../orders/presentation/widgets/order_tile.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: BlocProvider(
        create: (context) => sl<OrdersBloc>()..add(const OrdersStarted()),
        child: const _OrdersView(),
      ),
    );
  }
}

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  final _scrollController = ScrollController();

  static const _loadMoreThresholdPx = 200.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final position = _scrollController.position;
    final nearBottom =
        position.pixels >= position.maxScrollExtent - _loadMoreThresholdPx;
    if (nearBottom) {
      // The BLoC itself guards against duplicate/simultaneous requests —
      // the UI can safely fire this on every qualifying scroll event.
      context.read<OrdersBloc>().add(const OrdersLoadMore());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        if (state is OrdersInitial || state is OrdersLoadingFirstPage) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is OrdersError && state.previousItems.isEmpty) {
          return _ErrorView(
            message: state.message,
            onRetry: () =>
                context.read<OrdersBloc>().add(const OrdersStarted()),
          );
        }

        final items = state is OrdersLoaded
            ? state.items
            : state is OrdersError
                ? state.previousItems
                : const [];

        if (items.isEmpty) {
          return const _EmptyView();
        }

        final isLoadingMore = state is OrdersLoaded && state.isLoadingMore;
        final laterPageFailed = state is OrdersError;

        return RefreshIndicator(
          onRefresh: () async {
            context.read<OrdersBloc>().add(const OrdersRefreshed());
            // Give the BLoC a moment to emit before the indicator hides.
            await Future<void>.delayed(const Duration(milliseconds: 300));
          },
          child: ListView.separated(
            controller: _scrollController,
            itemCount: items.length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index < items.length) {
                return OrderTile(order: items[index]);
              }

              // Footer row: loading spinner / inline retry / nothing.
              if (isLoadingMore) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (laterPageFailed) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry loading more'),
                      onPressed: () => context
                          .read<OrdersBloc>()
                          .add(const OrdersLoadMore()),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('No orders found'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
