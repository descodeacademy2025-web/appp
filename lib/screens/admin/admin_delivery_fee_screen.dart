import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../core/localization.dart';

/// Admin screen for managing delivery fees
class AdminDeliveryFeeScreen extends StatefulWidget {
  const AdminDeliveryFeeScreen({super.key});

  @override
  State<AdminDeliveryFeeScreen> createState() => _AdminDeliveryFeeScreenState();
}

class _AdminDeliveryFeeScreenState extends State<AdminDeliveryFeeScreen> {
  late TextEditingController _baseFeeController;
  late TextEditingController _minOrderController;
  late TextEditingController _freeAboveController;
  bool _isActive = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _baseFeeController = TextEditingController();
    _minOrderController = TextEditingController();
    _freeAboveController = TextEditingController();

    // Load current delivery fee
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDeliveryFee();
    });
  }

  @override
  void dispose() {
    _baseFeeController.dispose();
    _minOrderController.dispose();
    _freeAboveController.dispose();
    super.dispose();
  }

  void _loadDeliveryFee() {
    final deliveryFeeProvider =
        Provider.of<DeliveryFeeProvider>(context, listen: false);
    final fee = deliveryFeeProvider.deliveryFee;

    if (fee != null) {
      _baseFeeController.text = fee.baseFee.toStringAsFixed(2);
      _minOrderController.text = fee.minOrderAmount.toStringAsFixed(2);
      _freeAboveController.text = fee.freeDeliveryAbove.toStringAsFixed(2);
      _isActive = fee.isActive;
    }
  }

  Future<void> _saveFee() async {
    try {
      final baseFee = double.tryParse(_baseFeeController.text) ?? 0.0;
      final minOrder = double.tryParse(_minOrderController.text) ?? 0.0;
      final freeAbove = double.tryParse(_freeAboveController.text) ?? 0.0;

      if (baseFee < 0 || minOrder < 0 || freeAbove < 0) {
        _showError('Prices cannot be negative');
        return;
      }

      setState(() => _isSaving = true);

      final updatedFee = DeliveryFee(
        id: 'default',
        baseFee: baseFee,
        minOrderAmount: minOrder,
        freeDeliveryAbove: freeAbove,
        isActive: _isActive,
      );

      final deliveryFeeProvider =
          Provider.of<DeliveryFeeProvider>(context, listen: false);
      final success = await deliveryFeeProvider.updateDeliveryFee(updatedFee);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.call(AppStrings.settingsSaved) ??
                  'Settings saved successfully',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        _showError('Failed to save settings');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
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

    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.call(AppStrings.manageFees) ?? 'Manage Delivery Fees'),
      ),
      body: Consumer<DeliveryFeeProvider>(
        builder: (context, deliveryFeeProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Fee Settings',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Configure delivery fees that will be automatically applied to all new orders.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Base Fee Field
                TextFormField(
                  controller: _baseFeeController,
                  decoration: InputDecoration(
                    labelText:
                        loc?.call(AppStrings.baseFee) ?? 'Base Delivery Fee',
                    prefixText: '\$ ',
                    prefixIcon: const Icon(Icons.local_shipping),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    helperText: 'The standard delivery fee for all orders',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),

                // Min Order Field
                TextFormField(
                  controller: _minOrderController,
                  decoration: InputDecoration(
                    labelText:
                        loc?.call(AppStrings.minOrder) ?? 'Minimum Order Amount',
                    prefixText: '\$ ',
                    prefixIcon: const Icon(Icons.shopping_cart),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    helperText:
                        'Minimum order amount to qualify for delivery',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),

                // Free Above Field
                TextFormField(
                  controller: _freeAboveController,
                  decoration: InputDecoration(
                    labelText: loc?.call(AppStrings.freeAbove) ??
                        'Free Delivery Above Amount',
                    prefixText: '\$ ',
                    prefixIcon: const Icon(Icons.card_giftcard),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    helperText:
                        'Orders above this amount get free delivery (set to 0 to disable)',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),

                // Active Toggle
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivery Service Active',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Enable/disable delivery service',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Switch(
                        value: _isActive,
                        onChanged: (value) {
                          setState(() => _isActive = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Current Settings Display
                if (deliveryFeeProvider.deliveryFee != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Settings',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                        _buildSettingRow(
                          'Base Fee:',
                          '\$${deliveryFeeProvider.deliveryFee!.baseFee.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 8),
                        _buildSettingRow(
                          'Minimum Order:',
                          '\$${deliveryFeeProvider.deliveryFee!.minOrderAmount.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 8),
                        _buildSettingRow(
                          'Free Delivery Above:',
                          deliveryFeeProvider.deliveryFee!.freeDeliveryAbove >
                                  0
                              ? '\$${deliveryFeeProvider.deliveryFee!.freeDeliveryAbove.toStringAsFixed(2)}'
                              : 'Disabled',
                        ),
                        const SizedBox(height: 8),
                        _buildSettingRow(
                          'Status:',
                          deliveryFeeProvider.deliveryFee!.isActive
                              ? 'Active'
                              : 'Inactive',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Save Button
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveFee,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor:
                        Theme.of(context).colorScheme.primary,
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: _isSaving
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
                          loc?.call(AppStrings.save) ?? 'Save Settings',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
