import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

/// Admin screen for viewing completed orders (delivered or cancelled)
class AdminCompletedOrdersScreen extends StatefulWidget {
  const AdminCompletedOrdersScreen({super.key});

  @override
  State<AdminCompletedOrdersScreen> createState() =>
      _AdminCompletedOrdersScreenState();
}

class _AdminCompletedOrdersScreenState extends State<AdminCompletedOrdersScreen> {
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderProvider>().loadOrders();
    });
  }

  Map<String, List<Order>> _groupOrdersByDate(List<Order> orders) {
    final grouped = <String, List<Order>>{};
    final sorted = List<Order>.from(orders)
      ..sort((a, b) => (b.updatedAt ?? b.createdAt).compareTo(a.updatedAt ?? a.createdAt));
    
    for (final order in sorted) {
      final date = order.updatedAt ?? order.createdAt;
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(order);
    }
    
    // ترتيب المفاتيح من الأحدث للأقدم
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => a.compareTo(b));
    
    final sortedGrouped = <String, List<Order>>{};
    for (final key in sortedKeys) {
      sortedGrouped[key] = grouped[key]!;
    }
    
    return sortedGrouped;
  }

  String _formatDateHeader(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final dateOnly = DateTime(date.year, date.month, date.day);
      
      if (dateOnly == today) return 'Today';
      if (dateOnly == yesterday) return 'Yesterday';
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  double _calculateDailyRevenue(List<Order> dailyOrders) {
    return dailyOrders.fold<double>(0.0, (sum, order) => sum + order.totalPrice);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Orders'),
        elevation: 0,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              // Tab selector
              Container(
                padding: const EdgeInsets.all(8),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 0,
                      label: Text('Delivered'),
                      icon: Icon(Icons.check_circle),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('Cancelled'),
                      icon: Icon(Icons.cancel),
                    ),
                    ButtonSegment(
                      value: 2,
                      label: Text('All'),
                      icon: Icon(Icons.list),
                    ),
                  ],
                  selected: {_selectedTabIndex},
                  onSelectionChanged: (Set<int> newSelection) {
                    setState(() {
                      _selectedTabIndex = newSelection.first;
                    });
                  },
                ),
              ),
              // List of completed orders
              Expanded(
                child: _buildOrdersList(orderProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrdersList(OrderProvider orderProvider) {
    final completedOrders = orderProvider.completedOrdersSortedByLatest;

    if (completedOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.done_all_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No completed orders',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      );
    }

    final filteredOrders = _filterOrders(completedOrders);

    if (filteredOrders.isEmpty) {
      return Center(
        child: Text(
          _selectedTabIndex == 0
              ? 'No delivered orders'
              : _selectedTabIndex == 1
                  ? 'No cancelled orders'
                  : 'No completed orders',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }

    final groupedOrders = _groupOrdersByDate(filteredOrders);

    return ListView.builder(
      itemCount: groupedOrders.keys.length,
      padding: const EdgeInsets.all(8),
      itemBuilder: (context, dateIndex) {
        final dateKey = groupedOrders.keys.toList()[dateIndex];
        final dailyOrders = groupedOrders[dateKey]!;
        final dailyRevenue = _calculateDailyRevenue(dailyOrders);
        final dateHeader = _formatDateHeader(dateKey);

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              color: Colors.grey[100],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateHeader,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${dailyOrders.length} order${dailyOrders.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${dailyRevenue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Daily revenue',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: dailyOrders.length,
              itemBuilder: (context, orderIndex) {
                final order = dailyOrders[orderIndex];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  color: order.status == OrderStatus.cancelled
                      ? Colors.red.withOpacity(0.05)
                      : Colors.green.withOpacity(0.05),
                  child: ExpansionTile(
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: order.status == OrderStatus.delivered
                                ? Colors.green
                                : Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            order.status.name.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.customerName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Order ID: ${order.id.substring(0, 8)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${order.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      'Completed: ${order.updatedAt?.toString().substring(0, 19) ?? 'N/A'}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildOrderDetailSection(order),
                            const SizedBox(height: 16),
                            _buildSummarySection(order),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderDetailSection(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Order Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        _buildDetailRow('Customer', order.customerName),
        _buildDetailRow('Phone', order.customerPhone),
        _buildDetailRow('Address', order.customerAddress),
        if (order.deliveryUserName != null)
          _buildDetailRow('Delivered By', order.deliveryUserName!),
        if (order.notes != null && order.notes!.isNotEmpty)
          _buildDetailRow('Notes', order.notes!),
        const Divider(),
        const Text(
          'Items',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        ...order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.sandwich.name} x${item.quantity}'),
                  Text('\$${item.totalPrice.toStringAsFixed(2)}'),
                ],
              ),
            )),
        if (order.addOns.isNotEmpty) ...[
          const Divider(),
          const Text(
            'Add-ons',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          ...order.addOns.map((addon) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${addon.name} x${addon.quantity}'),
                    Text('\$${addon.totalPrice.toStringAsFixed(2)}'),
                  ],
                ),
              )),
        ],
        const Divider(),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(Order order) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Items Total'),
              Text('\$${order.itemsTotal.toStringAsFixed(2)}'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Add-ons Total'),
              Text('\$${order.addOnsTotal.toStringAsFixed(2)}'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Delivery Fee'),
              Text('\$${order.deliveryFee.toStringAsFixed(2)}'),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Price',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '\$${order.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Created'),
              Text(order.createdAt.toString().substring(0, 19)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Completed'),
              Text(order.updatedAt?.toString().substring(0, 19) ?? 'N/A'),
            ],
          ),
        ],
      ),
    );
  }

  List<Order> _filterOrders(List<Order> orders) {
    if (_selectedTabIndex == 0) {
      return orders.where((o) => o.status == OrderStatus.delivered).toList();
    } else if (_selectedTabIndex == 1) {
      return orders.where((o) => o.status == OrderStatus.cancelled).toList();
    }
    return orders;
  }
}
