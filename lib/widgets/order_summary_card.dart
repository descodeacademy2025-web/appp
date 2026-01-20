import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../utils/order_grouping_utils.dart';

/// Widget that displays order statistics summary for admin
/// Shows total orders, revenue, and status breakdown
class OrderSummaryCard extends StatelessWidget {
  final List<Order> orders;
  final bool showDetailedStats;

  const OrderSummaryCard({
    Key? key,
    required this.orders,
    this.showDetailedStats = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = OrderGroupingUtils.getOrderStatistics(orders);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Orders Summary',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          
          // Main Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Total Orders
              _buildStatItem(
                context,
                icon: Icons.receipt_long,
                label: 'Total Orders',
                value: stats.totalOrders.toString(),
              ),
              // Total Revenue
              _buildStatItem(
                context,
                icon: Icons.attach_money,
                label: 'Total Revenue',
                value: '\$${stats.totalRevenue.toStringAsFixed(2)}',
              ),
              // Average Order Value
              if (showDetailedStats)
                _buildStatItem(
                  context,
                  icon: Icons.trending_up,
                  label: 'Avg Order',
                  value: '\$${stats.averageOrderValue.toStringAsFixed(2)}',
                ),
            ],
          ),
          
          // Detailed Status Breakdown (if enabled)
          if (showDetailedStats) ...[
            const SizedBox(height: 16),
            Divider(
              color: Colors.white.withOpacity(0.3),
              thickness: 1,
            ),
            const SizedBox(height: 16),
            Text(
              'Orders by Status',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            _buildStatusGrid(context, stats),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusGrid(BuildContext context, OrderStatistics stats) {
    final statusItems = [
      ('Pending', stats.pendingOrders, Colors.orange),
      ('Preparing', stats.preparingOrders, Colors.blue),
      ('Assigned', stats.assignedOrders, Colors.purple),
      ('On Way', stats.onTheWayOrders, Colors.indigo),
      ('Delivered', stats.deliveredOrders, Colors.green),
      ('Cancelled', stats.cancelledOrders, Colors.red),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.1,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: statusItems.map((item) {
        final (label, count, color) = item;
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withOpacity(0.5),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                count.toString(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Compact version of summary card for limited space
class OrderSummaryCompact extends StatelessWidget {
  final List<Order> orders;

  const OrderSummaryCompact({
    Key? key,
    required this.orders,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = OrderGroupingUtils.getOrderStatistics(orders);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCompactStat(
            context,
            icon: Icons.receipt_long,
            value: stats.totalOrders.toString(),
            label: 'Orders',
          ),
          Container(
            height: 40,
            width: 1,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          ),
          _buildCompactStat(
            context,
            icon: Icons.attach_money,
            value: '\$${stats.totalRevenue.toStringAsFixed(0)}',
            label: 'Revenue',
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStat(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
