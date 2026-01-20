import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/language_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/order_card.dart';
import '../../widgets/grouped_orders_list.dart';
import 'delivery_order_detail_screen.dart';
import 'delivery_history_screen.dart';

/// Delivery home screen - shows assigned orders
class DeliveryHomeScreen extends StatefulWidget {
  const DeliveryHomeScreen({super.key});

  @override
  State<DeliveryHomeScreen> createState() => _DeliveryHomeScreenState();
}

class _DeliveryHomeScreenState extends State<DeliveryHomeScreen> {
  int _completedCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
      _loadCompletedCount();
    });
  }

  Future<void> _loadOrders() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;
    if (currentUser != null) {
      await orderProvider.loadOrdersByDeliveryUserId(currentUser.id);
    }
  }

  Future<void> _loadCompletedCount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;
    if (currentUser != null) {
      await orderProvider.getCompletedOrdersCount(currentUser.id);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayCompleted = orderProvider.orders
          .where((order) {
            final completionDate = order.updatedAt ?? order.createdAt;
            final completionDay = DateTime(
              completionDate.year,
              completionDate.month,
              completionDate.day,
            );
            return (order.status == OrderStatus.delivered ||
                    order.status == OrderStatus.cancelled) &&
                completionDay == today;
          })
          .length;
      setState(() => _completedCount = todayCompleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DeliveryHistoryScreen()),
              );
            },
          ),
          // Language Toggle Icon
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, _) {
              return IconButton(
                icon: Text(
                  languageProvider.isArabic ? 'EN' : 'ع',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                onPressed: () {
                  languageProvider.toggleLanguage();
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card - Completed Orders
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '$_completedCount',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Completed',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Orders List
          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, orderProvider, _) {
                if (orderProvider.isLoading) {
                  return const LoadingWidget();
                }

                final orders = orderProvider.orders
                    .where((order) =>
                        order.status != OrderStatus.delivered &&
                        order.status != OrderStatus.cancelled)
                    .toList();

                if (orders.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.delivery_dining,
                    title: 'No assigned orders',
                    message: 'New orders will appear here',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await _loadOrders();
                    await _loadCompletedCount();
                  },
                  child: GroupedOrdersList(
                    orders: orders,
                    onOrderTap: (order) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeliveryOrderDetailScreen(order: order),
                        ),
                      ).then((_) {
                        _loadOrders();
                        _loadCompletedCount();
                      });
                    },
                    orderCardBuilder: (order) => OrderCard(order: order),
                    emptyStateTitle: 'No assigned orders',
                    emptyStateMessage: 'New orders will appear here',
                    emptyStateIcon: Icons.delivery_dining,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

