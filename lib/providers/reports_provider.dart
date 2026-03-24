import 'dart:async';
import 'package:flutter/material.dart';
import '../data/entities/transaction_entity.dart';
import '../data/repositories/transaction_repository.dart';
import '../utils/date_utils.dart';

class ReportsProvider extends ChangeNotifier {
  final TransactionRepository _repo;

  late final StreamSubscription<void> _txSub;

  ReportsProvider(this._repo) {

    try {
      _txSub = _repo.onTransactionsChanged.listen((_) {
        loadReports();
      });
    } catch (e) {

      print('ReportsProvider: failed to subscribe to tx changes: $e');
    }
  }

  double todayTotalTTC = 0;
  double yesterdayTotalTTC = 0;
  int todayTransactions = 0;
  int yesterdayTransactions = 0;

  int totalTransactionsCount = 0;
  List<String> transactionDates = [];
  List<Map<String, dynamic>> topItemsToday = [];
  List<Map<String, dynamic>> topItemsYesterday = [];

  void loadReports() {
    try {

      final allTx = _repo.getAllTransactions();


      totalTransactionsCount = allTx.length;
      transactionDates = allTx.map((t) => t.createdAt.toIso8601String()).toList();


      final todayDate = AppDateUtils.today();
      final yesterdayDate = AppDateUtils.yesterday();

      final todayTx = allTx.where((tx) {
        final txDate = DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
        return txDate == todayDate;
      }).toList();

      final yesterdayTx = allTx.where((tx) {
        final txDate = DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
        return txDate == yesterdayDate;
      }).toList();

      todayTotalTTC = todayTx.fold(0.0, (sum, tx) => sum + tx.totalTTC);
      yesterdayTotalTTC = yesterdayTx.fold(0.0, (sum, tx) => sum + tx.totalTTC);

      todayTransactions = todayTx.length;
      yesterdayTransactions = yesterdayTx.length;

      topItemsToday = _computeTopItems(todayTx);
      topItemsYesterday = _computeTopItems(yesterdayTx);

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading reports: $e');

      todayTotalTTC = 0;
      yesterdayTotalTTC = 0;
      todayTransactions = 0;
      yesterdayTransactions = 0;
      topItemsToday = [];
      topItemsYesterday = [];
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> _computeTopItems(List<TransactionEntity> txs) {
    final Map<int, double> itemQuantities = {};

    for (var tx in txs) {
      final lines = _repo.getTransactionLines(tx.id);
      for (var line in lines) {
        if (line.kind == "normal" && line.itemId != null) {
          itemQuantities[line.itemId!] =
              (itemQuantities[line.itemId!] ?? 0) + line.qty;
        } else if (line.kind == "container") {
          final components = _repo.getContainerComponents(line.id);
          for (var comp in components) {
            itemQuantities[comp.itemId] =
                (itemQuantities[comp.itemId] ?? 0) + (comp.ratio * line.qty);
          }
        }
      }
    }

    final sorted = itemQuantities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(5).map((e) => {
      "itemId": e.key,
      "qty": e.value,
    }).toList();
  }

  @override
  void dispose() {
    try {
      _txSub.cancel();
    } catch (_) {}
    super.dispose();
  }
}
