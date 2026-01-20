import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import 'admin_menu_screen.dart';
import 'admin_new_orders_screen.dart';
import 'admin_preparing_orders_screen.dart';
import 'admin_orders_with_delivery_screen.dart';
import 'admin_completed_orders_screen.dart';
import 'admin_delivery_users_screen.dart';
import 'admin_delivery_statistics_screen.dart';

/// Admin home screen with navigation
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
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
      body: SingleChildScrollView(
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(16),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 0.75,
          children: [
            // 📋 Order Management Section
            _buildMenuCard(
              context,
              icon: Icons.inbox,
              title: 'New Orders',
              description: 'Pending orders (FCFS)',
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminNewOrdersScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              icon: Icons.kitchen,
              title: 'Preparing',
              description: 'Orders being prepared',
              color: Colors.amber,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPreparingOrdersScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              icon: Icons.local_shipping,
              title: 'With Delivery',
              description: 'Orders in transit',
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminOrdersWithDeliveryScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              icon: Icons.done_all,
              title: 'Completed',
              description: 'Delivered & Cancelled',
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminCompletedOrdersScreen()),
                );
              },
            ),
            
            // 🚚 Delivery Management Section
            _buildMenuCard(
              context,
              icon: Icons.person_add,
              title: 'Delivery Users',
              description: 'Manage delivery staff',
              color: Colors.purple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDeliveryUsersScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              icon: Icons.bar_chart,
              title: 'Delivery Stats',
              description: 'Performance metrics',
              color: Colors.teal,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDeliveryStatisticsScreen()),
                );
              },
            ),
            
            // 🍽️ Menu Management Section
            _buildMenuCard(
              context,
              icon: Icons.restaurant_menu,
              title: 'Menu',
              description: 'Manage sandwiches',
              color: Colors.red,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminMenuScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
    Color color = Colors.blue,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

