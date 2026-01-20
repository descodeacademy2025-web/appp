import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/delivery_provider.dart';

/// Admin screen for managing delivery users (create, enable, disable, delete)
class AdminDeliveryUsersScreen extends StatefulWidget {
  const AdminDeliveryUsersScreen({super.key});

  @override
  State<AdminDeliveryUsersScreen> createState() => _AdminDeliveryUsersScreenState();
}

class _AdminDeliveryUsersScreenState extends State<AdminDeliveryUsersScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _phoneController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _phoneController = TextEditingController();

    // Load delivery users on init
    Future.microtask(() {
      context.read<DeliveryProvider>().loadDeliveryUsers();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showCreateDeliveryUserDialog() {
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _phoneController.clear();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Consumer<DeliveryProvider>(
          builder: (context, deliveryProvider, _) {
            return AlertDialog(
              title: const Text('Create New Delivery User'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password (min 6 characters)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    if (deliveryProvider.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red),
                          ),
                          child: Text(
                            deliveryProvider.error ?? '',
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: deliveryProvider.isLoading
                      ? null
                      : () async {
                          final success = await deliveryProvider.createDeliveryUser(
                            name: _nameController.text,
                            email: _emailController.text,
                            password: _passwordController.text,
                            phone: _phoneController.text,
                          );

                          if (success && mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Delivery user created successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                  child: deliveryProvider.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Users Management'),
        elevation: 0,
      ),
      body: Consumer<DeliveryProvider>(
        builder: (context, deliveryProvider, _) {
          if (deliveryProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              // Tab selector
              Container(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(
                            value: 0,
                            label: Text('Active'),
                            icon: Icon(Icons.check_circle),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text('Inactive'),
                            icon: Icon(Icons.block),
                          ),
                          ButtonSegment(
                            value: 2,
                            label: Text('All'),
                            icon: Icon(Icons.people),
                          ),
                        ],
                        selected: {_selectedTabIndex},
                        onSelectionChanged: (Set<int> newSelection) {
                          setState(() {
                            _selectedTabIndex = newSelection.first;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // List of delivery users
              Expanded(
                child: _buildDeliveryUsersList(deliveryProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDeliveryUserDialog,
        tooltip: 'Add Delivery User',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDeliveryUsersList(DeliveryProvider deliveryProvider) {
    final List<dynamic> users;

    if (_selectedTabIndex == 0) {
      users = deliveryProvider.activeDeliveryUsers;
    } else if (_selectedTabIndex == 1) {
      users = deliveryProvider.inactiveDeliveryUsers;
    } else {
      users = deliveryProvider.deliveryUsers;
    }

    if (users.isEmpty) {
      return Center(
        child: Text(
          _selectedTabIndex == 0
              ? 'No active delivery users'
              : _selectedTabIndex == 1
                  ? 'No inactive delivery users'
                  : 'No delivery users yet',
          style: const TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final stats = deliveryProvider.getDeliveryStats(user.id);
        final isActive = user.isActive ?? false;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  isActive ? Colors.green : Colors.grey,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(user.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: ${user.email}'),
                Text('Phone: ${user.phone}'),
                if (stats != null)
                  Text(
                    'Delivered: ${stats.totalOrdersDelivered} | Earnings: \$${stats.totalEarnings.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (BuildContext context) => [
                PopupMenuItem(
                  enabled: !isActive,
                  child: const Text('Enable'),
                  onTap: () async {
                    await deliveryProvider.enableDeliveryUser(user.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('User enabled'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                ),
                PopupMenuItem(
                  enabled: isActive,
                  child: const Text('Disable'),
                  onTap: () async {
                    await deliveryProvider.disableDeliveryUser(user.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('User disabled'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                ),
                PopupMenuItem(
                  child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Confirm Delete'),
                          content: Text('Delete ${user.name} from delivery users?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await deliveryProvider.deleteDeliveryUser(user.id);
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('User deleted'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              child: const Text('Delete',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            onTap: () {
              deliveryProvider.selectDeliveryUser(user.id);
              // Can navigate to delivery statistics screen
            },
          ),
        );
      },
    );
  }
}
