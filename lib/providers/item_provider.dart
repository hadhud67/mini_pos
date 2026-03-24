
import 'package:flutter/material.dart';
import '../data/entities/item_entity.dart';
import '../data/repositories/item_repository.dart';

class ItemProvider extends ChangeNotifier {
  final ItemRepository _repo;
  List<ItemEntity> _items = [];
  List<ItemEntity> _filteredItems = [];
  int _selectedCategoryId = 0;
  String _lastSearchQuery = '';
  bool _isGridView = false;

  ItemProvider(this._repo) {
    loadItems();
  }

  List<ItemEntity> get items => _items;
  List<ItemEntity> get filteredItems => _filteredItems;
  int get selectedCategoryId => _selectedCategoryId;
  bool get isGridView => _isGridView;
  String get searchQuery => _lastSearchQuery;

  void loadItems() {
    _items = _repo.getAll();
    _filteredItems = [];
    _selectedCategoryId = 0;
    _lastSearchQuery = '';
    notifyListeners();
  }

  void setSelectedCategory(int categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setGridView(bool value) {
    if (_isGridView == value) return;
    _isGridView = value;
    notifyListeners();
  }

  void toggleGridView() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  void addItem(ItemEntity item) {
    _repo.add(item);
    loadItems();
  }

  void updateItem(ItemEntity item) {
    _repo.update(item);
    loadItems();
  }

  void deleteItem(int id) {
    _repo.delete(id);
    loadItems();
  }

  void searchItems(String query) {
    _lastSearchQuery = query;
    if (query.isEmpty) {
      if (_selectedCategoryId == 0) {
        _filteredItems = [];
      } else {
        _filteredItems = _repo.filterByCategory(_selectedCategoryId);
      }
    } else {
      final searched = _repo.searchByName(query);
      _filteredItems = _selectedCategoryId == 0
          ? searched
          : searched.where((item) => item.categoryId == _selectedCategoryId).toList();
    }
    notifyListeners();
  }

  void filterByCategory(int categoryId) {
    _selectedCategoryId = categoryId;
    if (_lastSearchQuery.isNotEmpty) {
      _filteredItems = _repo.searchByName(_lastSearchQuery)
          .where((item) => item.categoryId == categoryId)
          .toList();
    } else {
      _filteredItems = _repo.filterByCategory(categoryId);
    }
    notifyListeners();
  }

  void clearFilter() {
    _filteredItems = [];
    _selectedCategoryId = 0;
    _lastSearchQuery = '';
    notifyListeners();
  }

  void clearSearch() {
    searchItems('');
  }

  ItemEntity? getItemById(int id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }
}
