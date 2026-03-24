
import 'package:flutter/material.dart';
import '../data/entities/category_entity.dart';
import '../data/entities/item_entity.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/item_repository.dart';

class InitialData {
  static Future<void> loadInitialData(
      CategoryRepository categoryRepo,
      ItemRepository itemRepo,
      ) async {

    final existingCategories = categoryRepo.getAll();
    if (existingCategories.isNotEmpty) {
      return;
    }


    final beverages = CategoryEntity(
      name: 'Beverages',
      colorHex: 0xFF2196F3, // Blue
      iconName: Icons.local_cafe.codePoint.toString(),
    );
    categoryRepo.add(beverages);

    final snacks = CategoryEntity(
      name: 'Snacks',
      colorHex: 0xFFFF9800, // Orange
      iconName: Icons.fastfood.codePoint.toString(),
    );
    categoryRepo.add(snacks);

    final dairy = CategoryEntity(
      name: 'Dairy',
      colorHex: 0xFF4CAF50, // Green
      iconName: Icons.egg.codePoint.toString(),
    );
    categoryRepo.add(dairy);

    final bakery = CategoryEntity(
      name: 'Bakery',
      colorHex: 0xFF9C27B0, // Purple
      iconName: Icons.bakery_dining.codePoint.toString(),
    );
    categoryRepo.add(bakery);


    final categories = categoryRepo.getAll();


    for (var category in categories) {
      switch (category.name) {
        case 'Beverages':
          _createBeverages(itemRepo, category.id);
          break;
        case 'Snacks':
          _createSnacks(itemRepo, category.id);
          break;
        case 'Dairy':
          _createDairy(itemRepo, category.id);
          break;
        case 'Bakery':
          _createBakery(itemRepo, category.id);
          break;
      }
    }
  }

  static void _createBeverages(ItemRepository itemRepo, int categoryId) {
    final beverages = [
      ItemEntity(
        name: 'Coca Cola',
        sku: 'BEV001',
        categoryId: categoryId,
        priceHT: 1.50,
        isActive: true,
      ),
      ItemEntity(
        name: 'Pepsi',
        sku: 'BEV002',
        categoryId: categoryId,
        priceHT: 1.40,
        isActive: true,
      ),
      ItemEntity(
        name: 'Mineral Water',
        sku: 'BEV003',
        categoryId: categoryId,
        priceHT: 1.00,
        isActive: true,
      ),
      ItemEntity(
        name: 'Orange Juice',
        sku: 'BEV004',
        categoryId: categoryId,
        priceHT: 2.50,
        isActive: true,
      ),
      ItemEntity(
        name: 'Coffee',
        sku: 'BEV005',
        categoryId: categoryId,
        priceHT: 3.00,
        isActive: true,
      ),
      ItemEntity(
        name: 'Tea',
        sku: 'BEV006',
        categoryId: categoryId,
        priceHT: 2.00,
        isActive: true,
      ),
    ];

    for (var item in beverages) {
      itemRepo.add(item);
    }
  }

  static void _createSnacks(ItemRepository itemRepo, int categoryId) {
    final snacks = [
      ItemEntity(
        name: 'Potato Chips',
        sku: 'SNK001',
        categoryId: categoryId,
        priceHT: 2.00,
        isActive: true,
      ),
      ItemEntity(
        name: 'Chocolate Bar',
        sku: 'SNK002',
        categoryId: categoryId,
        priceHT: 2.50,
        isActive: true,
      ),
      ItemEntity(
        name: 'Popcorn',
        sku: 'SNK003',
        categoryId: categoryId,
        priceHT: 1.80,
        isActive: true,
      ),
      ItemEntity(
        name: 'Granola Bar',
        sku: 'SNK004',
        categoryId: categoryId,
        priceHT: 1.20,
        isActive: true,
      ),
      ItemEntity(
        name: 'Cookies',
        sku: 'SNK005',
        categoryId: categoryId,
        priceHT: 2.20,
        isActive: true,
      ),
    ];

    for (var item in snacks) {
      itemRepo.add(item);
    }
  }

  static void _createDairy(ItemRepository itemRepo, int categoryId) {
    final dairy = [
      ItemEntity(
        name: 'Milk 1L',
        sku: 'DRY001',
        categoryId: categoryId,
        priceHT: 2.80,
        isActive: true,
      ),
      ItemEntity(
        name: 'Yogurt',
        sku: 'DRY002',
        categoryId: categoryId,
        priceHT: 1.50,
        isActive: true,
      ),
      ItemEntity(
        name: 'Cheese',
        sku: 'DRY003',
        categoryId: categoryId,
        priceHT: 3.50,
        isActive: true,
      ),
      ItemEntity(
        name: 'Butter',
        sku: 'DRY004',
        categoryId: categoryId,
        priceHT: 2.90,
        isActive: true,
      ),
    ];

    for (var item in dairy) {
      itemRepo.add(item);
    }
  }

  static void _createBakery(ItemRepository itemRepo, int categoryId) {
    final bakery = [
      ItemEntity(
        name: 'Bread',
        sku: 'BKR001',
        categoryId: categoryId,
        priceHT: 2.20,
        isActive: true,
      ),
      ItemEntity(
        name: 'Croissant',
        sku: 'BKR002',
        categoryId: categoryId,
        priceHT: 1.80,
        isActive: true,
      ),
      ItemEntity(
        name: 'Muffin',
        sku: 'BKR003',
        categoryId: categoryId,
        priceHT: 2.00,
        isActive: true,
      ),
      ItemEntity(
        name: 'Bagel',
        sku: 'BKR004',
        categoryId: categoryId,
        priceHT: 1.60,
        isActive: true,
      ),
    ];

    for (var item in bakery) {
      itemRepo.add(item);
    }
  }
}