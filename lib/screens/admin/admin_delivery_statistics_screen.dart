import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/delivery_provider.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';

/// Admin screen for viewing delivery statistics and performance
class AdminDeliveryStatisticsScreen extends StatefulWidget {
  const AdminDeliveryStatisticsScreen({super.key});

  @override
  State<AdminDeliveryStatisticsScreen> createState() =>
      _AdminDeliveryStatisticsScreenState();
}

class _AdminDeliveryStatisticsScreenState
    extends State<AdminDeliveryStatisticsScreen> {
  @override
  void initState() {
    super.initState();
    // Load delivery users and stats on init
    Future.microtask(() {
      context.read<DeliveryProvider>().loadDeliveryUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Statistics'),
        elevation: 0,
      ),
      body: Consumer<DeliveryProvider>(
        builder: (context, deliveryProvider, _) {
          if (deliveryProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall Statistics Cards
                _buildOverallStatsCards(deliveryProvider),
                const SizedBox(height: 24),
                // Top Performers
                _buildTopPerformers(deliveryProvider),
                const SizedBox(height: 24),
                // All Delivery Users Statistics
                _buildAllDeliveryUsersStats(deliveryProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverallStatsCards(DeliveryProvider deliveryProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overall Statistics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatCard(
              title: 'Total Users',
              value: deliveryProvider.totalDeliveryUsers.toString(),
              icon: Icons.people,
              color: Colors.blue,
            ),
            _buildStatCard(
              title: 'Active Users',
              value: deliveryProvider.activeDeliveryUsersCount.toString(),
              icon: Icons.check_circle,
              color: Colors.green,
            ),
            _buildStatCard(
              title: 'Total Delivered',
              value: deliveryProvider.getTotalDeliveredOrders().toString(),
              icon: Icons.local_shipping,
              color: Colors.orange,
            ),
            _buildStatCard(
              title: 'Total Earnings',
              value: '\$${deliveryProvider.getTotalEarnings().toStringAsFixed(2)}',
              icon: Icons.monetization_on,
              color: Colors.green,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPerformers(DeliveryProvider deliveryProvider) {
    final topPerformers = deliveryProvider.getTopPerformers(limit: 3);

    if (topPerformers.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              'No delivery data available',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top Performers',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          itemCount: topPerformers.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final stats = topPerformers[index];
            final rank = index + 1;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getRankColor(rank),
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(stats.deliveryUserName),
                subtitle: Text(
                  'Delivered: ${stats.totalOrdersDelivered} | Earnings: \$${stats.totalEarnings.toStringAsFixed(2)}',
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAllDeliveryUsersStats(DeliveryProvider deliveryProvider) {
    final allStats = deliveryProvider.getAllStatsSorted();

    if (allStats.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              'No delivery users available',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'All Delivery Users Performance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          itemCount: allStats.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final stats = allStats[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                title: Text(stats.deliveryUserName),
                subtitle: Text(
                  'Delivered: ${stats.totalOrdersDelivered} | In Progress: ${stats.totalOrdersInProgress}',
                  style: const TextStyle(fontSize: 12),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          'Total Delivered Orders',
                          stats.totalOrdersDelivered.toString(),
                          Colors.green,
                        ),
                        _buildDetailRow(
                          'Orders In Progress',
                          stats.totalOrdersInProgress.toString(),
                          Colors.blue,
                        ),
                        _buildDetailRow(
                          'Cancelled Orders',
                          stats.totalOrdersCancelled.toString(),
                          Colors.red,
                        ),
                        _buildDetailRow(
                          'Total Earnings',
                          '\$${stats.totalEarnings.toStringAsFixed(2)}',
                          Colors.orange,
                        ),
                        _buildDetailRow(
                          'Total Orders',
                          stats.totalOrders.toString(),
                          Colors.purple,
                        ),
                      ],
                    ),
                  ),
                  // View Delivery History Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _showDeliveryHistory(context, stats.deliveryUserId);
                        },
                        icon: const Icon(Icons.history),
                        label: const Text('View Delivery History'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey;
      case 3:
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  void _showDeliveryHistory(BuildContext context, String deliveryUserId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return FutureBuilder<List<Order>>(
          future: OrderService().getOrdersByDeliveryUserId(deliveryUserId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Dialog(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Dialog(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No delivery history'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final orders = snapshot.data!
                .where((order) =>
                    order.status == OrderStatus.delivered ||
                    order.status == OrderStatus.cancelled)
                .toList();

            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Delivery History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return ListTile(
                            title: Text('Order #${order.id.substring(0, 8)}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Customer: ${order.customerName}'),
                                Text('Address: ${order.customerAddress}'),
                                Text(
                                  'Status: ${order.status.name.toUpperCase()}',
                                  style: TextStyle(
                                    color: order.status == OrderStatus.delivered
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              '\$${order.totalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
