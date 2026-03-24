
import 'package:flutter/material.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/entities/item_entity.dart';
import '../data/entities/transaction_entity.dart';
import '../data/entities/container_component_entity.dart';

class CartLine {
  final ItemEntity? item;
  double qty;
  final bool isContainer;
  final List<ContainerComponentEntity> components;
  String name;

  CartLine({
    this.item,
    required this.qty,
    required this.isContainer,
    required this.components,
    this.name = "Container",
  });


  double lineHT(ItemRepository itemRepo) {
    if (isContainer) {
      double sum = 0;
      for (var comp in components) {
        final compItem = itemRepo.getById(comp.itemId);
        if (compItem != null) {
          sum += comp.ratio * compItem.priceHT;
        }
      }
      return sum * qty;
    } else {
      return (item?.priceHT ?? 0) * qty;
    }
  }


  double lineTTC(ItemRepository itemRepo) {
    return lineHT(itemRepo) * 1.11;
  }
}

class POSProvider extends ChangeNotifier {
  final TransactionRepository _txRepo;
  final ItemRepository _itemRepo;
  final List<CartLine> _cart = [];
  String _currentOperation = 'sale';

  POSProvider(this._txRepo, this._itemRepo);

  List<CartLine> get cart => _cart;
  ItemRepository get itemRepo => _itemRepo;
  String get currentOperation => _currentOperation;

  void setOperation(String operation) {
    _currentOperation = operation;
    notifyListeners();
  }

  void addItem(ItemEntity item, {double qty = 1}) {

    final existingIndex = _cart.indexWhere(
            (line) => !line.isContainer && line.item?.id == item.id
    );

    if (existingIndex >= 0) {

      _cart[existingIndex].qty += qty;
    } else {

      _cart.add(CartLine(
        item: item,
        qty: qty,
        isContainer: false,
        components: [],
        name: item.name,
      ));
    }
    notifyListeners();
  }

  void addContainer(List<ContainerComponentEntity> components, {double qty = 1, String name = "Container"}) {
    _cart.add(CartLine(
      item: null,
      qty: qty,
      isContainer: true,
      components: components,
      name: name,
    ));
    notifyListeners();
  }

  void removeLine(int index) {
    if (index >= 0 && index < _cart.length) {
      _cart.removeAt(index);
      notifyListeners();
    }
  }

  void changeQuantity(int index, double newQty) {
    if (index >= 0 && index < _cart.length && newQty > 0) {
      _cart[index].qty = newQty;
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  double get totalHT {
    return _cart.fold(0, (sum, line) => sum + line.lineHT(_itemRepo));
  }

  double get vatAmount => totalHT * 0.11;

  double get totalTTC => totalHT + vatAmount;

  Future<TransactionEntity> checkout(String paymentMethod) async {
    final multiplier = _currentOperation == "refund" ? -1 : 1;

    final tx = TransactionEntity(
      type: _currentOperation,
      totalHT: totalHT * multiplier,
      vatAmount: vatAmount * multiplier,
      totalTTC: totalTTC * multiplier,
    );

    await _txRepo.saveTransaction(tx, _cart, _itemRepo);
    clearCart();
    return tx;
  }

  double calculateContainerTotalRatio(Map<int, double> itemRatios) {
    return itemRatios.values.fold(0.0, (sum, ratio) => sum + ratio);
  }

  double calculateContainerRemainingRatio(Map<int, double> itemRatios) {
    return 1.0 - calculateContainerTotalRatio(itemRatios);
  }

  Map<int, double> applyContainerRatioChange({
    required Map<int, double> itemRatios,
    required int itemId,
    required double delta,
  }) {
    final updated = Map<int, double>.from(itemRatios);
    final current = updated[itemId] ?? 0.0;
    final next = (current + delta).clamp(0.0, 1.0);
    if (next <= 0) {
      updated.remove(itemId);
    } else {
      updated[itemId] = next;
    }
    return updated;
  }

  String? validateContainerSelection(Map<int, double> itemRatios) {
    if (itemRatios.isEmpty) {
      return 'Please select at least one item';
    }
    final total = calculateContainerTotalRatio(itemRatios);
    if (total > 1.0) {
      return 'Total ratio cannot exceed 1.0';
    }
    if (total <= 0) {
      return 'Total ratio must be greater than 0';
    }
    return null;
  }


  List<ContainerComponentEntity> createContainerComponents(Map<int, double> itemRatios) {
    return itemRatios.entries.map((entry) {
      return ContainerComponentEntity(
        transactionLineId: 0,
        itemId: entry.key,
        ratio: entry.value,
      );
    }).toList();
  }

  bool get hasActiveItems {
    return _itemRepo.getAll().any((item) => item.isActive);
  }


  TransactionRepository get transactionRepository => _txRepo;
  ItemRepository get itemRepository => _itemRepo;
}
