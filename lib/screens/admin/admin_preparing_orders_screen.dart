import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/delivery_provider.dart';

/// Admin screen for managing orders in "Preparing" status
/// Admin can view preparing orders and assign delivery persons
class AdminPreparingOrdersScreen extends StatefulWidget {
  const AdminPreparingOrdersScreen({super.key});

  @override
  State<AdminPreparingOrdersScreen> createState() =>
      _AdminPreparingOrdersScreenState();
}

class _AdminPreparingOrdersScreenState extends State<AdminPreparingOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparing Orders'),
        elevation: 0,
      ),
      body: Consumer2<OrderProvider, DeliveryProvider>(
        builder: (context, orderProvider, deliveryProvider, _) {
          // Get orders with status = Preparing
          final preparingOrders = orderProvider.orders
              .where((order) => order.status == OrderStatus.preparing)
              .toList()
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

          if (preparingOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.done,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No preparing orders',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All orders are either pending or assigned',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: preparingOrders.length,
            itemBuilder: (context, index) {
              final order = preparingOrders[index];
              final priority = index + 1;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#$priority',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order ${order.id.substring(0, 8)}',
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order.customerPhone,
                              style:
                                  Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '\$${order.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order Details Section
                          _buildSectionTitle(context, 'Order Details'),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Order ID',
                            order.id,
                          ),
                          _buildDetailRow(
                            'Customer Phone',
                            order.customerPhone,
                          ),
                          _buildDetailRow(
                            'Delivery Address',
                            order.customerAddress,
                            isAddress: true,
                          ),
                          if (order.notes != null && order.notes!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildDetailRow(
                              'Notes',
                              order.notes ?? '',
                            ),
                          ],
                          const SizedBox(height: 12),

                          // Items Section
                          _buildSectionTitle(context, 'Items'),
                          const SizedBox(height: 12),
                          ...order.items.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${item.sandwich.name} × ${item.quantity}',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  Text(
                                    '\$${item.totalPrice.toStringAsFixed(2)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Price',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '\$${order.totalPrice.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Assignment Section
                          _buildSectionTitle(context, 'Assign to Delivery'),
                          const SizedBox(height: 12),
                          if (deliveryProvider.activeDeliveryUsers.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'No active delivery users available',
                                style: TextStyle(
                                  color: Colors.red[700],
                                ),
                              ),
                            )
                          else
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Select Delivery User',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                prefixIcon: const Icon(Icons.person),
                              ),
                              items: deliveryProvider.activeDeliveryUsers
                                  .map((user) {
                                return DropdownMenuItem(
                                  value: user.id,
                                  child: Text(user.name),
                                );
                              }).toList(),
                              onChanged: (selectedUserId) {
                                if (selectedUserId != null) {
                                  _assignOrder(
                                    context,
                                    order,
                                    selectedUserId,
                                  );
                                }
                              },
                              hint: const Text('Choose delivery user'),
                            ),
                          const SizedBox(height: 16),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    _updateOrderStatus(
                                      context,
                                      order,
                                      OrderStatus.assigned,
                                    );
                                  },
                                  icon: const Icon(Icons.check),
                                  label: const Text('Mark as Assigned'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _showCancelDialog(context, order);
                                  },
                                  icon: const Icon(Icons.close),
                                  label: const Text('Cancel Order'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isAddress = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            maxLines: isAddress ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _assignOrder(
    BuildContext context,
    Order order,
    String deliveryUserId,
  ) {
    final orderProvider = context.read<OrderProvider>();
    final deliveryProvider = context.read<DeliveryProvider>();

    try {
      // Get delivery user name for message
      final deliveryUser = deliveryProvider.activeDeliveryUsers
          .firstWhere((user) => user.id == deliveryUserId);

      // Assign order to delivery user
      orderProvider.assignOrderToDelivery(
        order.id,
        deliveryUserId,
        deliveryUser.name,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order assigned to ${deliveryUser.name}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _updateOrderStatus(
    BuildContext context,
    Order order,
    OrderStatus status,
  ) {
    final orderProvider = context.read<OrderProvider>();

    try {
      orderProvider.updateOrderStatus(order.id, status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order status updated to ${status.name}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showCancelDialog(BuildContext context, Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text(
          'Are you sure you want to cancel this order? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Order'),
          ),
          TextButton(
            onPressed: () {
              final orderProvider = context.read<OrderProvider>();
              orderProvider.updateOrderStatus(order.id, OrderStatus.cancelled);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order cancelled'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text(
              'Cancel Order',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
