import 'package:flutter/material.dart';
import '../data/entities/item_entity.dart';


class ItemFormProvider extends ChangeNotifier {

  final nameController = TextEditingController();
  final skuController = TextEditingController();
  final priceController = TextEditingController();
  final formKey = GlobalKey<FormState>();


  int? itemId;
  int? selectedCategoryId;
  bool isActive = true;
  bool isTTCInput = false;
  bool isLoading = false;


  String get itemName => nameController.text;
  String get sku => skuController.text;
  double? get priceValue => double.tryParse(priceController.text);


  void loadItem(ItemEntity item) {
    itemId = item.id;
    nameController.text = item.name;
    skuController.text = item.sku ?? '';
    priceController.text = item.priceHT.toStringAsFixed(2);
    selectedCategoryId = item.categoryId;
    isActive = item.isActive;
    isLoading = false;
    notifyListeners();
  }


  void reset() {
    itemId = null;
    nameController.clear();
    skuController.clear();
    priceController.clear();
    selectedCategoryId = null;
    isActive = true;
    isTTCInput = false;
    isLoading = false;
    notifyListeners();
  }


  void setCategory(int? categoryId) {
    selectedCategoryId = categoryId;
    notifyListeners();
  }

  void toggleActive(bool value) {
    isActive = value;
    notifyListeners();
  }

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setTTCInput(bool value) {
    isTTCInput = value;
    notifyListeners();
  }

  double ttcFromHt(double ht) => ht * 1.11;

  double htFromTtc(double ttc) => ttc / 1.11;


  double calculateOtherPrice() {
    final price = priceValue ?? 0;
    if (isTTCInput) {
      return htFromTtc(price);
    } else {
      return ttcFromHt(price);
    }
  }

  void convertPrice(bool toTTC) {
    final currentPrice = priceValue ?? 0;
    if (currentPrice <= 0) return;

    if (toTTC && !isTTCInput) {

      priceController.text = ttcFromHt(currentPrice).toStringAsFixed(2);
    } else if (!toTTC && isTTCInput) {

      priceController.text = htFromTtc(currentPrice).toStringAsFixed(2);
    }

    isTTCInput = toTTC;
    notifyListeners();
  }


  bool validate() {
    return formKey.currentState?.validate() ?? false;
  }


  ItemEntity createItem() {
    final inputPrice = priceValue ?? 0;
    final priceHT = isTTCInput ? htFromTtc(inputPrice) : inputPrice;

    return ItemEntity(
      name: nameController.text.trim(),
      sku: skuController.text.isEmpty ? null : skuController.text.trim(),
      categoryId: selectedCategoryId!,
      priceHT: priceHT,
      isActive: isActive,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    skuController.dispose();
    priceController.dispose();
    super.dispose();
  }
}