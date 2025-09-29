import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/po_provider.dart';
import '../providers/auth_provider.dart';
import '../models/purchase_order.dart';

class PODetailScreen extends StatefulWidget {
  final PurchaseOrder po;

  const PODetailScreen({super.key, required this.po});

  @override
  State<PODetailScreen> createState() => _PODetailScreenState();
}

class _PODetailScreenState extends State<PODetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.po.item.name),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.canEditPO() && widget.po.status == POStatus.draft) {
                return IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    // Navigate to edit screen
                    _showEditDialog();
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.canApprovePO() && widget.po.status == POStatus.pendingApproval) {
                return PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'approve') {
                      _approvePO();
                    } else if (value == 'reject') {
                      _rejectPO();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'approve',
                      child: Row(
                        children: [
                          Icon(Icons.check, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Approve'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'reject',
                      child: Row(
                        children: [
                          Icon(Icons.close, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Reject'),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildStatusChip(widget.po.status),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${widget.po.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Item Information
            _buildSectionCard(
              'Item Information',
              [
                _buildInfoRow('Item Name', widget.po.item.name),
                _buildInfoRow('Class', widget.po.itemClass),
                _buildInfoRow('Category', widget.po.item.category),
                _buildInfoRow('Standard Price', '\$${widget.po.standardPrice.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 16),

            // Quantity Information
            _buildSectionCard(
              'Quantity Information',
              [
                _buildInfoRow('Last PO Quantities', widget.po.lastPOQuantities.toStringAsFixed(2)),
                _buildInfoRow('Last Price', '\$${widget.po.lastPrice.toStringAsFixed(2)}'),
                _buildInfoRow('Consumed Quantities', widget.po.consumedQuantities.toStringAsFixed(2)),
                _buildInfoRow('Available Quantities', widget.po.availableQuantities.toStringAsFixed(2)),
                _buildInfoRow('PO Quantities', widget.po.poQuantities.toStringAsFixed(2)),
                _buildInfoRow('Current Price', '\$${widget.po.currentPrice.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 16),

            // Price Variance
            if (widget.po.priceVariance != null) ...[
              _buildPriceVarianceCard(),
              const SizedBox(height: 16),
            ],

            // Approval History
            if (widget.po.approvals.isNotEmpty) ...[
              _buildApprovalHistoryCard(),
              const SizedBox(height: 16),
            ],

            // Comments
            if (widget.po.comments.isNotEmpty) ...[
              _buildCommentsCard(),
              const SizedBox(height: 16),
            ],

            // Metadata
            _buildSectionCard(
              'Metadata',
              [
                _buildInfoRow('Created By', widget.po.createdBy),
                _buildInfoRow('Branch', widget.po.branch),
                _buildInfoRow('Created At', _formatDateTime(widget.po.createdAt)),
                if (widget.po.updatedAt != null)
                  _buildInfoRow('Updated At', _formatDateTime(widget.po.updatedAt!)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriceVarianceCard() {
    final variance = widget.po.priceVariance!;
    Color color;
    IconData icon;
    String text;

    switch (variance.flag) {
      case PriceFlag.red:
        color = Colors.red;
        icon = Icons.trending_up;
        text = 'High Price Variance';
        break;
      case PriceFlag.green:
        color = Colors.green;
        icon = Icons.trending_down;
        text = 'Price Savings';
        break;
      case PriceFlag.neutral:
        color = Colors.grey;
        icon = Icons.trending_flat;
        text = 'Standard Price';
        break;
    }

    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Standard Price', '\$${variance.standardPrice.toStringAsFixed(2)}'),
            _buildInfoRow('Current Price', '\$${variance.currentPrice.toStringAsFixed(2)}'),
            _buildInfoRow('Difference', '\$${variance.difference.toStringAsFixed(2)}'),
            _buildInfoRow('Percentage', '${variance.percentage.toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildApprovalHistoryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Approval History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.po.approvals.map((approval) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${approval.role.toUpperCase()} - ${approval.approvedBy}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          _formatDateTime(approval.approvedAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (approval.comment != null)
                          Text(
                            approval.comment!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Comments',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.po.comments.map((comment) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        comment.userName,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDateTime(comment.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(comment.comment),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  void _showEditDialog() {
    // Show edit dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Purchase Order'),
        content: const Text('Edit functionality would be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _approvePO() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Purchase Order'),
        content: const Text('Are you sure you want to approve this purchase order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Implement approval logic
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Purchase Order approved'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _rejectPO() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Purchase Order'),
        content: const Text('Are you sure you want to reject this purchase order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Implement rejection logic
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Purchase Order rejected'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
