import 'package:flutter/material.dart';
import '../models/item.dart';
import '../utils/database_helper.dart';

class ItemProvider with ChangeNotifier {
  List<Item> _items = [];
  List<Item> _filteredItems = [];
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'all';
  String _searchQuery = '';

  List<Item> get items => _items;
  List<Item> get filteredItems => _filteredItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await DatabaseHelper.instance.getAllItems();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load items: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadItemsByCategory(String category) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await DatabaseHelper.instance.getItemsByCategory(category);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load items: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createItem(Item item) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.insertItem(item);
      _items.add(item);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create item: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateItem(Item item) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.updateItem(item);
      final index = _items.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _items[index] = item;
        _applyFilters();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update item: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(String itemId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await DatabaseHelper.instance.deleteItem(itemId);
      _items.removeWhere((item) => item.id == itemId);
      _applyFilters();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete item: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Item?> getItemById(String id) async {
    try {
      return await DatabaseHelper.instance.getItemById(id);
    } catch (e) {
      _error = 'Failed to get item: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = 'all';
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredItems = _items.where((item) {
      // Category filter
      if (_selectedCategory != 'all' && item.category != _selectedCategory) {
        return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!item.name.toLowerCase().contains(query) &&
            !item.itemClass.toLowerCase().contains(query)) {
          return false;
        }
      }

      return item.isActive;
    }).toList();
  }

  List<Item> getItemsByCategory(String category) {
    return _items.where((item) => item.category == category).toList();
  }

  List<Item> searchItems(String query) {
    if (query.isEmpty) return _items;
    
    return _items.where((item) {
      final searchQuery = query.toLowerCase();
      return item.name.toLowerCase().contains(searchQuery) ||
             item.itemClass.toLowerCase().contains(searchQuery);
    }).toList();
  }

  Map<String, List<Item>> getItemsByClass() {
    Map<String, List<Item>> itemsByClass = {};
    for (var item in _filteredItems) {
      if (!itemsByClass.containsKey(item.itemClass)) {
        itemsByClass[item.itemClass] = [];
      }
      itemsByClass[item.itemClass]!.add(item);
    }
    return itemsByClass;
  }

  double getAveragePrice() {
    if (_filteredItems.isEmpty) return 0.0;
    return _filteredItems.fold(0.0, (sum, item) => sum + item.standardPrice) / _filteredItems.length;
  }

  Item? getItemWithHighestPrice() {
    if (_filteredItems.isEmpty) return null;
    return _filteredItems.reduce((a, b) => a.standardPrice > b.standardPrice ? a : b);
  }

  Item? getItemWithLowestPrice() {
    if (_filteredItems.isEmpty) return null;
    return _filteredItems.reduce((a, b) => a.standardPrice < b.standardPrice ? a : b);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
