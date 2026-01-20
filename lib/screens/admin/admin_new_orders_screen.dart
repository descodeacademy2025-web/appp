import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/delivery_provider.dart';
import '../../models/order_model.dart';

/// Admin screen for viewing and managing new orders (FCFS - First Come First Served)
class AdminNewOrdersScreen extends StatefulWidget {
  const AdminNewOrdersScreen({super.key});

  @override
  State<AdminNewOrdersScreen> createState() => _AdminNewOrdersScreenState();
}

class _AdminNewOrdersScreenState extends State<AdminNewOrdersScreen> {
  String? _selectedDeliveryUserId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderProvider>().loadPendingOrders();
      context.read<DeliveryProvider>().loadDeliveryUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Orders'),
        elevation: 0,
      ),
      body: Consumer2<OrderProvider, DeliveryProvider>(
        builder: (context, orderProvider, deliveryProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Get new orders sorted by priority (FCFS - oldest first)
          final newOrders = orderProvider.newOrdersSortedByPriority;

          if (newOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No new orders',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: newOrders.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final order = newOrders[index];
              final priority = index + 1;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#$priority',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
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
                    'Created: ${order.createdAt.toString().substring(0, 19)}',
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
                          _buildAssignDeliverySection(
                            context,
                            order,
                            deliveryProvider,
                            orderProvider,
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
        _buildDetailRow('Items Total', '\$${order.itemsTotal.toStringAsFixed(2)}'),
        _buildDetailRow(
          'Add-ons Total',
          '\$${order.addOnsTotal.toStringAsFixed(2)}',
        ),
        _buildDetailRow(
          'Delivery Fee',
          '\$${order.deliveryFee.toStringAsFixed(2)}',
        ),
        const Divider(),
        _buildDetailRow(
          'Total Price',
          '\$${order.totalPrice.toStringAsFixed(2)}',
          bold: true,
        ),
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
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
        ],
      ),
    );
  }

  Widget _buildAssignDeliverySection(
    BuildContext context,
    Order order,
    DeliveryProvider deliveryProvider,
    OrderProvider orderProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Assign to Delivery Person',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        if (deliveryProvider.activeDeliveryUsers.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              border: Border.all(color: Colors.orange),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'No active delivery users available',
              style: TextStyle(color: Colors.orange),
            ),
          )
        else
          DropdownButton<String>(
            isExpanded: true,
            value: _selectedDeliveryUserId,
            hint: const Text('Select delivery person'),
            items: deliveryProvider.activeDeliveryUsers.map((user) {
              return DropdownMenuItem(
                value: user.id,
                child: Text(user.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedDeliveryUserId = value;
              });
            },
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _selectedDeliveryUserId == null ||
                        orderProvider.isLoading
                    ? null
                    : () async {
                        final deliveryUser = deliveryProvider
                            .getDeliveryUserById(_selectedDeliveryUserId!);
                        if (deliveryUser != null) {
                          final success =
                              await orderProvider.assignOrderToDelivery(
                            order.id,
                            _selectedDeliveryUserId!,
                            deliveryUser.name,
                          );

                          if (success && mounted) {
                            setState(() {
                              _selectedDeliveryUserId = null;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Order assigned to ${deliveryUser.name}',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      },
                icon: const Icon(Icons.check),
                label: const Text('Assign'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final success = await orderProvider.updateOrderStatus(
                    order.id,
                    OrderStatus.preparing,
                  );
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Order marked as preparing'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.timer),
                label: const Text('Preparing'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
