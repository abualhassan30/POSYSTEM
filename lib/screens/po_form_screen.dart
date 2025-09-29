import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/po_provider.dart';
import '../providers/item_provider.dart';
import '../providers/auth_provider.dart';
import '../models/purchase_order.dart';
import '../models/item.dart';
import '../models/user.dart';

class POFormScreen extends StatefulWidget {
  final String category;

  const POFormScreen({super.key, required this.category});

  @override
  State<POFormScreen> createState() => _POFormScreenState();
}

class _POFormScreenState extends State<POFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _consumedQuantitiesController = TextEditingController();
  final _availableQuantitiesController = TextEditingController();
  final _poQuantitiesController = TextEditingController();
  final _currentPriceController = TextEditingController();

  Item? _selectedItem;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ItemProvider>(context, listen: false).loadItemsByCategory(widget.category);
    });
  }

  @override
  void dispose() {
    _consumedQuantitiesController.dispose();
    _availableQuantitiesController.dispose();
    _poQuantitiesController.dispose();
    _currentPriceController.dispose();
    super.dispose();
  }

  void _onItemSelected(Item item) {
    setState(() {
      _selectedItem = item;
      _currentPriceController.text = item.standardPrice.toString();
    });
  }

  Future<void> _submitPO() async {
    if (_formKey.currentState!.validate() && _selectedItem != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final currentUser = authProvider.currentUser!;

        final po = PurchaseOrder(
          id: const Uuid().v4(),
          itemId: _selectedItem!.id,
          item: _selectedItem!,
          itemClass: _selectedItem!.itemClass,
          standardPrice: _selectedItem!.standardPrice,
          lastPOQuantities: 0.0, // This would be fetched from last PO
          lastPrice: 0.0, // This would be fetched from last PO
          consumedQuantities: double.parse(_consumedQuantitiesController.text),
          availableQuantities: double.parse(_availableQuantitiesController.text),
          poQuantities: double.parse(_poQuantitiesController.text),
          currentPrice: double.parse(_currentPriceController.text),
          total: double.parse(_poQuantitiesController.text) * double.parse(_currentPriceController.text),
          status: POStatus.draft,
          createdBy: currentUser.id,
          branch: currentUser.branch,
          createdAt: DateTime.now(),
          priceVariance: PriceVariance(
            standardPrice: _selectedItem!.standardPrice,
            currentPrice: double.parse(_currentPriceController.text),
          ),
        );

        final poProvider = Provider.of<POProvider>(context, listen: false);
        final success = await poProvider.createPurchaseOrder(po);

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Purchase Order created successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(poProvider.error ?? 'Failed to create PO'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create ${widget.category == 'fish' ? 'Fish' : 'Raw Material'} PO'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submitPO,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Item Selection
              Consumer<ItemProvider>(
                builder: (context, itemProvider, child) {
                  return DropdownButtonFormField<Item>(
                    value: _selectedItem,
                    decoration: const InputDecoration(
                      labelText: 'Select Item',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    hint: const Text('Choose an item'),
                    items: itemProvider.filteredItems.map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Class: ${item.itemClass} | Price: \$${item.standardPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (Item? item) {
                      if (item != null) {
                        _onItemSelected(item);
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select an item';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Item Details (Read-only)
              if (_selectedItem != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Item Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Class: '),
                            Text(
                              _selectedItem!.itemClass,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Standard Price: '),
                            Text(
                              '\$${_selectedItem!.standardPrice.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Last PO Qty: '),
                            Text(
                              '0.0', // This would be fetched from last PO
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Last Price: '),
                            Text(
                              '\$0.00', // This would be fetched from last PO
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Consumed Quantities
              TextFormField(
                controller: _consumedQuantitiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Consumed Quantities',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.remove_circle_outline),
                  helperText: 'Enter consumed quantities (Cost Control)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter consumed quantities';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Available Quantities
              TextFormField(
                controller: _availableQuantitiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Available Quantities',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory),
                  helperText: 'Enter available quantities (Warehouse)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter available quantities';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // PO Quantities
              TextFormField(
                controller: _poQuantitiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'PO Quantities',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_cart),
                  helperText: 'Enter requested quantities (Chief)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter PO quantities';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Current Price
              TextFormField(
                controller: _currentPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Price',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                  helperText: 'Enter current market price (Chef)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter current price';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    // Recalculate total when price changes
                  });
                },
              ),
              const SizedBox(height: 16),

              // Price Variance Indicator
              if (_selectedItem != null && _currentPriceController.text.isNotEmpty) ...[
                _buildPriceVarianceIndicator(),
                const SizedBox(height: 16),
              ],

              // Total Calculation
              if (_poQuantitiesController.text.isNotEmpty && _currentPriceController.text.isNotEmpty) ...[
                Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${_calculateTotal().toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitPO,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Create Purchase Order',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceVarianceIndicator() {
    if (_selectedItem == null || _currentPriceController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentPrice = double.tryParse(_currentPriceController.text);
    if (currentPrice == null) return const SizedBox.shrink();

    final variance = PriceVariance(
      standardPrice: _selectedItem!.standardPrice,
      currentPrice: currentPrice,
    );

    Color color;
    IconData icon;
    String text;

    switch (variance.flag) {
      case PriceFlag.red:
        color = Colors.red;
        icon = Icons.trending_up;
        text = 'High Price: +${variance.percentage.toStringAsFixed(1)}%';
        break;
      case PriceFlag.green:
        color = Colors.green;
        icon = Icons.trending_down;
        text = 'Savings: ${variance.percentage.toStringAsFixed(1)}%';
        break;
      case PriceFlag.neutral:
        color = Colors.grey;
        icon = Icons.trending_flat;
        text = 'Standard Price';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateTotal() {
    final qty = double.tryParse(_poQuantitiesController.text) ?? 0.0;
    final price = double.tryParse(_currentPriceController.text) ?? 0.0;
    return qty * price;
  }
}
