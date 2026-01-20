import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_theme.dart';

/// Order tracking screen with visual status
class OrderTrackingScreen extends StatefulWidget {
  final Order order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late Order _order;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.assigned:
        return 'Assigned to Delivery';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.pending;
      case OrderStatus.preparing:
        return Icons.restaurant;
      case OrderStatus.assigned:
        return Icons.person;
      case OrderStatus.onTheWay:
        return Icons.local_shipping;
      case OrderStatus.delivered:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.preparing:
        return AppColors.primary;
      case OrderStatus.assigned:
        return Colors.blue;
      case OrderStatus.onTheWay:
        return Colors.blueAccent;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  int _getStatusIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.assigned:
        return 2;
      case OrderStatus.onTheWay:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isCancelling = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.cancelOrder(_order.id);

    setState(() => _isCancelling = false);

    if (mounted) {
      if (success) {
        final updatedOrder = orderProvider.getOrderById(_order.id);
        if (updatedOrder != null) {
          setState(() => _order = updatedOrder);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order cancelled successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to cancel order')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy - hh:mm a');
    final statusIndex = _getStatusIndex(_order.status);
    final statusSteps = [
      OrderStatus.pending,
      OrderStatus.preparing,
      OrderStatus.assigned,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${_order.id.substring(0, 8)}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        _getStatusIcon(_order.status),
                        size: 64,
                        color: _getStatusColor(_order.status),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _getStatusText(_order.status),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: _getStatusColor(_order.status),
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (statusIndex >= 0)
                Column(
                  children: statusSteps.asMap().entries.map((entry) {
                    final index = entry.key;
                    final stepStatus = entry.value;
                    final isCompleted = index <= statusIndex;
                    final isCurrent = index == statusIndex;

                    return Row(
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted
                                    ? _getStatusColor(stepStatus)
                                    : Colors.grey[300],
                                border: Border.all(
                                  color: isCurrent
                                      ? _getStatusColor(stepStatus)
                                      : Colors.grey[300]!,
                                  width: 2,
                                ),
                              ),
                              child: isCompleted
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : null,
                            ),
                            if (index < statusSteps.length - 1)
                              Container(
                                width: 2,
                                height: 40,
                                color: isCompleted ? AppColors.primary : Colors.grey[300],
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Text(
                              _getStatusText(stepStatus),
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                    color: isCompleted
                                        ? _getStatusColor(stepStatus)
                                        : Colors.grey,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              const SizedBox(height: 24),
              if (_order.status == OrderStatus.pending)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isCancelling ? null : _cancelOrder,
                      icon: _isCancelling
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.close),
                      label: const Text('Cancel Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              Text(
                'Order Items',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _order.items.length,
                  itemBuilder: (context, index) {
                    final item = _order.items[index];
                    return ListTile(
                      title: Text(item.sandwich.name),
                      subtitle: Text('Quantity: ${item.quantity}'),
                      trailing: Text(
                        '\$${item.totalPrice.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Details',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        context,
                        'Order ID',
                        _order.id.substring(0, 8),
                      ),
                      _buildDetailRow(
                        context,
                        'Order Date',
                        dateFormat.format(_order.createdAt),
                      ),
                      _buildDetailRow(
                        context,
                        'Total Price',
                        '\$${_order.totalPrice.toStringAsFixed(2)}',
                      ),
                      if (_order.deliveryUserName != null)
                        _buildDetailRow(
                          context,
                          'Delivery Person',
                          _order.deliveryUserName!,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

