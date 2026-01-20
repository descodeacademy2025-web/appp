import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/order_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/grouped_orders_list.dart';
import 'order_tracking_screen.dart';

/// Orders screen for customers
class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isFirstLoad) {
        _loadOrders();
        _isFirstLoad = false;
      }
    });
  }

  Future<void> _loadOrders() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;
    if (currentUser != null) {
      // Only load if orders list is empty to avoid redundant API calls
      if (orderProvider.orders.isEmpty && !orderProvider.isLoading) {
        await orderProvider.loadOrdersByCustomerId(currentUser.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return const LoadingWidget();
          }

          final orders = orderProvider.orders;

          if (orders.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.receipt_long,
              title: 'No orders yet',
              message: 'Your orders will appear here',
            );
          }

          return RefreshIndicator(
            onRefresh: _loadOrders,
            child: GroupedOrdersList(
              orders: orders,
              onOrderTap: (order) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(order: order),
                  ),
                );
              },
              orderCardBuilder: (order) => OrderCard(order: order),
              emptyStateTitle: 'No orders yet',
              emptyStateMessage: 'Your orders will appear here',
              emptyStateIcon: Icons.receipt_long,
            ),
          );
        },
      ),
    );
  }
}

