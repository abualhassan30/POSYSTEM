import 'package:flutter/material.dart';
import '../models/purchase_order.dart';
import '../models/item.dart';
import '../utils/database_helper.dart';

class POProvider with ChangeNotifier {
  List<PurchaseOrder> _purchaseOrders = [];
  List<PurchaseOrder> _filteredPOs = [];
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'all';
  String _selectedStatus = 'all';
  DateTime? _startDate;
  DateTime? _endDate;

  List<PurchaseOrder> get purchaseOrders => _purchaseOrders;
  List<PurchaseOrder> get filteredPOs => _filteredPOs;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  Future<void> loadPurchaseOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _purchaseOrders = await DatabaseHelper.instance.getAllPurchaseOrders();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load purchase orders: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPurchaseOrdersByStatus(String status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _purchaseOrders = await DatabaseHelper.instance.getPurchaseOrdersByStatus(status);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load purchase orders: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPurchaseOrdersByUser(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _purchaseOrders = await DatabaseHelper.instance.getPurchaseOrdersByUser(userId);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load purchase orders: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPurchaseOrder(PurchaseOrder po) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.insertPurchaseOrder(po);
      _purchaseOrders.add(po);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create purchase order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePurchaseOrder(PurchaseOrder po) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.updatePurchaseOrder(po);
      final index = _purchaseOrders.indexWhere((p) => p.id == po.id);
      if (index != -1) {
        _purchaseOrders[index] = po;
        _applyFilters();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update purchase order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePurchaseOrder(String poId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.deletePurchaseOrder(poId);
      _purchaseOrders.removeWhere((po) => po.id == poId);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete purchase order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<PurchaseOrder?> getPurchaseOrderById(String id) async {
    try {
      return await DatabaseHelper.instance.getPurchaseOrderById(id);
    } catch (e) {
      _error = 'Failed to get purchase order: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _selectedStatus = status;
    _applyFilters();
    notifyListeners();
  }

  void setDateRange(DateTime? startDate, DateTime? endDate) {
    _startDate = startDate;
    _endDate = endDate;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = 'all';
    _selectedStatus = 'all';
    _startDate = null;
    _endDate = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredPOs = _purchaseOrders.where((po) {
      // Category filter
      if (_selectedCategory != 'all' && po.item.category != _selectedCategory) {
        return false;
      }

      // Status filter
      if (_selectedStatus != 'all' && po.status.name != _selectedStatus) {
        return false;
      }

      // Date range filter
      if (_startDate != null && po.createdAt.isBefore(_startDate!)) {
        return false;
      }
      if (_endDate != null && po.createdAt.isAfter(_endDate!)) {
        return false;
      }

      return true;
    }).toList();
  }

  List<PurchaseOrder> getPOsByStatus(POStatus status) {
    return _purchaseOrders.where((po) => po.status == status).toList();
  }

  List<PurchaseOrder> getPOsByCategory(String category) {
    return _purchaseOrders.where((po) => po.item.category == category).toList();
  }

  double getTotalValue() {
    return _filteredPOs.fold(0.0, (sum, po) => sum + po.total);
  }

  int getPOsCount() {
    return _filteredPOs.length;
  }

  Map<String, int> getStatusCounts() {
    Map<String, int> counts = {};
    for (var po in _filteredPOs) {
      counts[po.status.displayName] = (counts[po.status.displayName] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, double> getCategoryValues() {
    Map<String, double> values = {};
    for (var po in _filteredPOs) {
      values[po.item.category] = (values[po.item.category] ?? 0.0) + po.total;
    }
    return values;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
