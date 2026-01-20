import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sandwich_provider.dart';
import '../../widgets/sandwich_card.dart';
import '../../widgets/loading_widget.dart';

import 'admin_sandwich_form_screen.dart';

/// Admin menu management screen
class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SandwichProvider>(context, listen: false).initialize();
    });
  }

  Future<void> _deleteSandwich(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Sandwich'),
        content: const Text('Are you sure you want to delete this sandwich?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Provider.of<SandwichProvider>(context, listen: false)
          .deleteSandwich(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sandwich deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminSandwichFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Consumer<SandwichProvider>(
        builder: (context, sandwichProvider, _) {
          if (sandwichProvider.isLoading) {
            return const LoadingWidget();
          }

          final sandwiches = sandwichProvider.sandwiches;

          if (sandwiches.isEmpty) {
            return const Center(
              child: Text('No sandwiches in menu'),
            );
          }

          return ListView.builder(
            itemCount: sandwiches.length,
            itemBuilder: (context, index) {
              final sandwich = sandwiches[index];
              return SandwichCard(
                sandwich: sandwich,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminSandwichFormScreen(
                              sandwich: sandwich,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteSandwich(sandwich.id),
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
}

