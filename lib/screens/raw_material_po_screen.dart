import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/po_provider.dart';
import '../providers/auth_provider.dart';
import '../models/purchase_order.dart';
import 'po_form_screen.dart';
import 'po_detail_screen.dart';

class RawMaterialPOScreen extends StatefulWidget {
  const RawMaterialPOScreen({super.key});

  @override
  State<RawMaterialPOScreen> createState() => _RawMaterialPOScreenState();
}

class _RawMaterialPOScreenState extends State<RawMaterialPOScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<POProvider>(context, listen: false).setCategoryFilter('rawMaterial');
      Provider.of<POProvider>(context, listen: false).loadPurchaseOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Raw Material Purchase Orders'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.canCreatePO()) {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const POFormScreen(category: 'rawMaterial'),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer<POProvider>(
        builder: (context, poProvider, child) {
          if (poProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (poProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    poProvider.error!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      poProvider.loadPurchaseOrders();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final rawMaterialPOs = poProvider.filteredPOs
              .where((po) => po.item.category == 'rawMaterial')
              .toList();

          if (rawMaterialPOs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Raw Material Purchase Orders',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first raw material PO',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await poProvider.loadPurchaseOrders();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rawMaterialPOs.length,
              itemBuilder: (context, index) {
                final po = rawMaterialPOs[index];
                return _buildPOCard(po);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildPOCard(PurchaseOrder po) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PODetailScreen(po: po),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      po.item.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusChip(po.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.category,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Class: ${po.itemClass}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.attach_money,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Total: \$${po.total.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.shopping_cart,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Qty: ${po.poQuantities.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.price_change,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Price: \$${po.currentPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              if (po.priceVariance != null) ...[
                const SizedBox(height: 8),
                _buildPriceVarianceIndicator(po.priceVariance!),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Created: ${_formatDate(po.createdAt)}',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'By: ${po.createdBy}',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(POStatus status) {
    Color color;
    switch (status) {
      case POStatus.draft:
        color = Colors.grey;
        break;
      case POStatus.pendingApproval:
        color = Colors.orange;
        break;
      case POStatus.approved:
        color = Colors.green;
        break;
      case POStatus.rejected:
        color = Colors.red;
        break;
      case POStatus.delivered:
        color = Colors.blue;
        break;
      case POStatus.cancelled:
        color = Colors.red[800]!;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriceVarianceIndicator(PriceVariance variance) {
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Purchase Orders'),
        content: Consumer<POProvider>(
          builder: (context, poProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: poProvider.selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('All')),
                    const DropdownMenuItem(value: 'draft', child: Text('Draft')),
                    const DropdownMenuItem(value: 'pendingApproval', child: Text('Pending Approval')),
                    const DropdownMenuItem(value: 'approved', child: Text('Approved')),
                    const DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                    const DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                    const DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                  ],
                  onChanged: (value) {
                    poProvider.setStatusFilter(value!);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Provider.of<POProvider>(context, listen: false).clearFilters();
              Navigator.of(context).pop();
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
