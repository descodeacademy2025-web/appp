import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';


/// Admin order detail screen - assign orders and change status
class AdminOrderDetailScreen extends StatefulWidget {
  final Order order;

  const AdminOrderDetailScreen({super.key, required this.order});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  OrderStatus? _selectedStatus;
  String? _selectedDeliveryUserId;
  List<User> _deliveryUsers = [];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status;
    _selectedDeliveryUserId = widget.order.deliveryUserId;
    _loadDeliveryUsers();
  }

  Future<void> _loadDeliveryUsers() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.loadDeliveryUsers();
    setState(() {
      _deliveryUsers = authProvider.deliveryUsers;
    });
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == null) return;

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.updateOrderStatus(widget.order.id, _selectedStatus!);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated')),
      );
    }
  }

  Future<void> _assignToDelivery() async {
    if (_selectedDeliveryUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery person')),
      );
      return;
    }

    final selectedUser = _deliveryUsers.firstWhere(
      (user) => user.id == _selectedDeliveryUserId,
    );

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.assignOrderToDelivery(
      widget.order.id,
      _selectedDeliveryUserId!,
      selectedUser.name,
    );

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order assigned successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${widget.order.id.substring(0, 8)}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Information Card
            _buildCustomerInfoCard(context),
            const SizedBox(height: 24),

            // Order Items
            Text(
              'Order Items',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.order.items.length,
                itemBuilder: (context, index) {
                  final item = widget.order.items[index];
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
            const SizedBox(height: 24),

            // Order Pricing Summary
            _buildPricingSummary(context),
            const SizedBox(height: 24),

            // Order Notes (if any)
            if (widget.order.notes != null && widget.order.notes!.isNotEmpty) ...[
              Text(
                'Customer Notes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(widget.order.notes!),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Change Status
            Text(
              'Change Order Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<OrderStatus>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                      ),
                      items: OrderStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(_getStatusText(status)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedStatus = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _updateStatus,
                        child: const Text('Update Status'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Assign to Delivery
            Text(
              'Assign to Delivery',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (_deliveryUsers.isEmpty)
                      const Text('No delivery users available')
                    else
                      DropdownButtonFormField<String>(
                        initialValue: _selectedDeliveryUserId,
                        decoration: const InputDecoration(
                          labelText: 'Delivery Person',
                        ),
                        items: _deliveryUsers.map((user) {
                          return DropdownMenuItem(
                            value: user.id,
                            child: Text(user.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedDeliveryUserId = value);
                        },
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _assignToDelivery,
                        child: const Text('Assign Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Order Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(context, 'Customer', widget.order.customerName),
                    _buildDetailRow(context, 'Phone', widget.order.customerPhone),
                    _buildDetailRow(
                      context,
                      'Total',
                      '\$${widget.order.totalPrice.toStringAsFixed(2)}',
                    ),
                    if (widget.order.deliveryUserName != null)
                      _buildDetailRow(
                        context,
                        'Assigned to',
                        widget.order.deliveryUserName!,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.assigned:
        return 'Assigned';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Widget _buildCustomerInfoCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Customer Name:',
              widget.order.customerName,
            ),
            _buildDetailRow(
              context,
              'Phone:',
              widget.order.customerPhone,
            ),
            _buildDetailRow(
              context,
              'Delivery Address:',
              widget.order.customerAddress,
              isMultiline: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSummary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              'Items Total:',
              '\$${widget.order.itemsTotal.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              context,
              'Add-ons Total:',
              '\$${widget.order.addOnsTotal.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              context,
              'Delivery Fee:',
              '\$${widget.order.deliveryFee.toStringAsFixed(2)}',
            ),
            const Divider(height: 16),
            _buildDetailRow(
              context,
              'Final Total:',
              '\$${widget.order.totalPrice.toStringAsFixed(2)}',
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    bool isMultiline = false,
    bool isBold = false,
  }) {
    final labelStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final valueStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      fontSize: isBold ? 16 : null,
    );

    if (isMultiline) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: labelStyle),
            const SizedBox(height: 4),
            Text(value, style: valueStyle),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle),
          Flexible(
            child: Text(
              value,
              style: valueStyle,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

