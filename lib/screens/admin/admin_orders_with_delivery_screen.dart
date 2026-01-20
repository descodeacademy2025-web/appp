import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

/// Admin screen for viewing orders currently with delivery persons
class AdminOrdersWithDeliveryScreen extends StatefulWidget {
  const AdminOrdersWithDeliveryScreen({super.key});

  @override
  State<AdminOrdersWithDeliveryScreen> createState() =>
      _AdminOrdersWithDeliveryScreenState();
}

class _AdminOrdersWithDeliveryScreenState
    extends State<AdminOrdersWithDeliveryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders With Delivery'),
        elevation: 0,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Get orders currently with delivery (assigned, on the way) sorted by priority
          final ordersWithDelivery =
              orderProvider.ordersWithDeliverySortedByPriority;

          if (ordersWithDelivery.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No orders with delivery',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: ordersWithDelivery.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final order = ordersWithDelivery[index];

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
                          color: _getStatusColor(order.status),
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
                            if (order.deliveryUserName != null)
                              Text(
                                'Driver: ${order.deliveryUserName}',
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
                    order.customerAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                          _buildStatusUpdateSection(context, order, orderProvider),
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
        if (order.deliveryUserName != null)
          _buildDetailRow('Assigned Driver', order.deliveryUserName!),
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

  Widget _buildStatusUpdateSection(
    BuildContext context,
    Order order,
    OrderProvider orderProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Update Status',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        if (order.status == OrderStatus.assigned)
          ElevatedButton.icon(
            onPressed: orderProvider.isLoading
                ? null
                : () async {
                    final success = await orderProvider.updateOrderStatus(
                      order.id,
                      OrderStatus.onTheWay,
                    );
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order marked as on the way'),
                          backgroundColor: Colors.blue,
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.directions),
            label: const Text('Mark as On The Way'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
          )
        else if (order.status == OrderStatus.onTheWay)
          ElevatedButton.icon(
            onPressed: orderProvider.isLoading
                ? null
                : () async {
                    final success = await orderProvider.updateOrderStatus(
                      order.id,
                      OrderStatus.delivered,
                    );
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order marked as delivered'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.check_circle),
            label: const Text('Mark as Delivered'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: orderProvider.isLoading
                ? null
                : () {
                    _showCancelDialog(context, order, orderProvider);
                  },
            icon: const Icon(Icons.close),
            label: const Text('Cancel Order'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  void _showCancelDialog(
    BuildContext context,
    Order order,
    OrderProvider orderProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Order'),
          content: const Text('Are you sure you want to cancel this order?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () async {
                final success = await orderProvider.updateOrderStatus(
                  order.id,
                  OrderStatus.cancelled,
                );
                if (success && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Order cancelled'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Yes', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.assigned:
        return Colors.blue;
      case OrderStatus.onTheWay:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
