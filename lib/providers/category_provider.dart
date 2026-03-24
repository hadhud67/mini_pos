
import 'package:flutter/material.dart';
import '../data/entities/category_entity.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/item_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repo;
  final ItemRepository? _itemRepo;
  List<CategoryEntity> _categories = [];

  CategoryProvider(this._repo, [this._itemRepo]) {
    loadCategories();
  }

  List<CategoryEntity> get categories => _categories;

  void loadCategories() {
    _categories = _repo.getAll();
    notifyListeners();
  }

  void addCategory(CategoryEntity category) {
    _repo.add(category);
    loadCategories();
  }

  void deleteCategory(int id) {
    _repo.delete(id);
    loadCategories();
  }

  void updateCategory(CategoryEntity category) {
    _repo.update(category);
    loadCategories();
  }

  int getCategoryItemCount(int categoryId) {
    if (_itemRepo == null) return 0;
    return _itemRepo.filterByCategory(categoryId).length;
  }

  CategoryEntity? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
