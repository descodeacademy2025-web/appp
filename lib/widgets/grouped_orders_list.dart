import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../utils/order_grouping_utils.dart';

/// Widget that displays orders grouped by date
/// Shows date chips/headers with orders underneath
class GroupedOrdersList extends StatelessWidget {
  final List<Order> orders;
  final Function(Order) onOrderTap;
  final Widget Function(Order) orderCardBuilder;
  final bool showEmptyState;
  final String emptyStateTitle;
  final String emptyStateMessage;
  final IconData emptyStateIcon;

  const GroupedOrdersList({
    Key? key,
    required this.orders,
    required this.onOrderTap,
    required this.orderCardBuilder,
    this.showEmptyState = true,
    this.emptyStateTitle = 'No orders',
    this.emptyStateMessage = 'Orders will appear here',
    this.emptyStateIcon = Icons.receipt_long,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty && showEmptyState) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              emptyStateIcon,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              emptyStateTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              emptyStateMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (orders.isEmpty) {
      return const SizedBox.shrink();
    }

    // Group orders by date
    final groupedOrders = OrderGroupingUtils.groupOrdersByDate(orders);
    
    // Sort date keys chronologically
    final sortedDateKeys = groupedOrders.keys.toList()
      ..sort((a, b) => OrderGroupingUtils.getDateKeySortIndex(a)
          .compareTo(OrderGroupingUtils.getDateKeySortIndex(b)));

    return ListView.builder(
      itemCount: sortedDateKeys.length,
      itemBuilder: (context, dateIndex) {
        final dateKey = sortedDateKeys[dateIndex];
        final dateOrders = groupedOrders[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Chip/Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Chip(
                label: Text(
                  OrderGroupingUtils.getDateDisplayText(dateKey),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
            // Orders for this date
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dateOrders.length,
              itemBuilder: (context, orderIndex) {
                final order = dateOrders[orderIndex];
                return GestureDetector(
                  onTap: () => onOrderTap(order),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: orderCardBuilder(order),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
