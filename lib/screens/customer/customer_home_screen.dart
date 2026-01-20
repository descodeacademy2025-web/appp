import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sandwich_provider.dart';
import 'customer_menu_screen.dart';
import 'customer_cart_screen.dart';
import 'customer_orders_screen.dart';

/// Main home screen for customers with bottom navigation tabs
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _selectedTabIndex = 0;

  // Tab configuration
  late final List<_TabConfig> _tabs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SandwichProvider>(context, listen: false).initialize();
    });

    _tabs = [
      _TabConfig(
        label: 'Menu',
        icon: Icons.restaurant_menu,
        widget: const _MenuTab(),
      ),
      _TabConfig(
        label: 'Cart',
        icon: Icons.shopping_cart,
        widget: const _CartTab(),
      ),
      _TabConfig(
        label: 'Orders',
        icon: Icons.receipt_long,
        widget: const _OrdersTab(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_selectedTabIndex != 0) {
          setState(() => _selectedTabIndex = 0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: _tabs[_selectedTabIndex].widget,
        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 0,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        onTap: (index) {
          setState(() => _selectedTabIndex = index);
        },
        items: _tabs
            .map((tab) => BottomNavigationBarItem(
                  icon: Icon(tab.icon),
                  label: tab.label,
                ))
            .toList(),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        showUnselectedLabels: true,
      ),
    );
  }
}

/// Tab configuration class
class _TabConfig {
  final String label;
  final IconData icon;
  final Widget widget;

  _TabConfig({
    required this.label,
    required this.icon,
    required this.widget,
  });
}

/// Menu Tab - Browse sandwiches
class _MenuTab extends StatelessWidget {
  const _MenuTab();

  @override
  Widget build(BuildContext context) {
    return const CustomerMenuScreen();
  }
}

/// Cart Tab - View and manage cart
class _CartTab extends StatelessWidget {
  const _CartTab();

  @override
  Widget build(BuildContext context) {
    return const CustomerCartScreen();
  }
}

/// Orders Tab - View order history and status
/// Uses StatefulWidget to preserve orders when switching tabs
class _OrdersTab extends StatefulWidget {
  const _OrdersTab();

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  @override
  Widget build(BuildContext context) {
    return const CustomerOrdersScreen();
  }
}
