import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../core/localization.dart';
import 'customer_orders_screen.dart';

/// Customer checkout screen for placing orders
class CustomerCheckoutScreen extends StatefulWidget {
  const CustomerCheckoutScreen({super.key});

  @override
  State<CustomerCheckoutScreen> createState() => _CustomerCheckoutScreenState();
}

class _CustomerCheckoutScreenState extends State<CustomerCheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _notesController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final deliveryFeeProvider =
          Provider.of<DeliveryFeeProvider>(context, listen: false);

      final currentUser = authProvider.currentUser;
      if (currentUser == null) {
        _showError('User not authenticated');
        return;
      }

      if (cartProvider.items.isEmpty) {
        _showError('Cart is empty');
        return;
      }

      // Calculate items total
      final itemsTotal = cartProvider.totalPrice;

      // Calculate delivery fee
      final deliveryFee = await deliveryFeeProvider
          .calculateDeliveryFee(itemsTotal);

      // Create location from address
      final deliveryLocation = AppLocation(
        latitude: 0.0,
        longitude: 0.0,
        address: _addressController.text.trim(),
      );

      // Create order with delivery fee
      final order = await orderProvider.createOrder(
        customerId: currentUser.id,
        customerName: currentUser.name,
        customerPhone: _phoneController.text.trim(),
        items: cartProvider.items,
        deliveryLocation: deliveryLocation,
        customerAddress: _addressController.text.trim(),
        deliveryFee: deliveryFee,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (order != null && mounted) {
        // Clear cart
        cartProvider.clearCart();

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.call(AppStrings.orderPlaced) ??
                  'Order placed successfully',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Navigate to orders screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CustomerOrdersScreen()),
        );
      }
    } catch (e) {
      _showError('Failed to place order: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isRTL = loc?.isRTL ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc?.call(AppStrings.checkout) ?? 'Checkout',
        ),
      ),
      body: Consumer3<CartProvider, DeliveryFeeProvider, AuthProvider>(
        builder: (context, cartProvider, deliveryFeeProvider, authProvider, _) {
          if (cartProvider.items.isEmpty) {
            return Center(
              child: Text(
                loc?.call(AppStrings.noOrders) ?? 'Your cart is empty',
              ),
            );
          }

          final itemsTotal = cartProvider.totalPrice;
          final deliveryFee = deliveryFeeProvider.deliveryFee?.baseFee ?? 0.0;
          final total = itemsTotal + deliveryFee;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Order Summary
                  _buildOrderSummary(
                    context,
                    itemsTotal,
                    deliveryFee,
                    total,
                    isRTL,
                    loc,
                  ),
                  const SizedBox(height: 24),

                  // Address Field
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: loc?.call(AppStrings.address) ?? 'Address',
                      prefixIcon: const Icon(Icons.location_on),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return loc?.call(AppStrings.fieldRequired) ??
                            'Address is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Phone Field
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: loc?.call(AppStrings.phone) ?? 'Phone',
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return loc?.call(AppStrings.fieldRequired) ??
                            'Phone is required';
                      }
                      if (value.length < 10) {
                        return 'Phone must be at least 10 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Notes Field (Optional)
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText:
                          '${loc?.call(AppStrings.submit) ?? 'Notes'} (Optional)',
                      hintText: 'Any special requests or notes...',
                      prefixIcon: const Icon(Icons.note),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 24),

                  // Place Order Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            loc?.call(AppStrings.placeOrder) ??
                                'Place Order',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Back Button
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      loc?.call(AppStrings.cancel) ?? 'Cancel',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary(
    BuildContext context,
    double itemsTotal,
    double deliveryFee,
    double total,
    bool isRTL,
    AppLocalizations? loc,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc?.call(AppStrings.orderTotal) ?? 'Order Summary',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
            loc?.call(AppStrings.subtotal) ?? 'Subtotal',
            '\$$itemsTotal',
            isRTL,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            loc?.call(AppStrings.deliveryFee) ?? 'Delivery Fee',
            '\$$deliveryFee',
            isRTL,
          ),
          const Divider(height: 16),
          _buildSummaryRow(
            loc?.call(AppStrings.total) ?? 'Total',
            '\$$total',
            isRTL,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    bool isRTL, {
    bool isBold = false,
  }) {
    final textStyle = isBold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : null;

    if (isRTL) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: textStyle),
          Text(label, style: textStyle),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textStyle),
        Text(value, style: textStyle),
      ],
    );
  }
}
