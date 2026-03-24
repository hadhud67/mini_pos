import 'dart:async';
import '../entities/transaction_entity.dart';
import '../entities/transaction_line_entity.dart';
import '../entities/container_component_entity.dart';
import '../repositories/item_repository.dart';
import '../../objectbox.g.dart';

class TransactionRepository {
  final Box<TransactionEntity> _txBox;
  final Box<TransactionLineEntity> _lineBox;
  final Box<ContainerComponentEntity> _compBox;
  final StreamController<void> _txChangeController = StreamController<void>.broadcast();


  Stream<void> get onTransactionsChanged => _txChangeController.stream;

  TransactionRepository(this._txBox, this._lineBox, this._compBox);

  Future<void> saveTransaction(
      TransactionEntity tx,
      List<dynamic> cart,
      ItemRepository itemRepo,
      ) async {
    final txId = _txBox.put(tx);

    for (var line in cart) {
      double unitPriceHT;
      double lineTotalHT;

      if (line.isContainer) {
        unitPriceHT = line.lineHT(itemRepo) / line.qty;
        lineTotalHT = line.lineHT(itemRepo);
      } else {
        unitPriceHT = line.item?.priceHT ?? 0;
        lineTotalHT = unitPriceHT * line.qty;
      }

      final lineEntity = TransactionLineEntity(
        transactionId: txId,
        kind: line.isContainer? "container" : "normal",
        itemId: line.item?.id,
        qty: line.qty,
        unitPriceHT: unitPriceHT,
        lineTotalHT: lineTotalHT,
      );

      final lineId = _lineBox.put(lineEntity);

      if (line.isContainer) {
        for (var comp in line.components) {
          _compBox.put(ContainerComponentEntity(
            transactionLineId: lineId,
            itemId: comp.itemId,
            ratio: comp.ratio,
          ));
        }
      }
    }

    try {
      _txChangeController.add(null);
    } catch (_) {}
  }

  @override
  void finalize() {

    try {
      _txChangeController.close();
    } catch (_) {}
  }

  List<TransactionEntity> getTransactionsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return _txBox.query(TransactionEntity_.createdAt.between(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch,
    )).build().find();
  }


  List<TransactionEntity> getAllTransactions() {
    return _txBox.getAll();
  }

  List<TransactionLineEntity> getTransactionLines(int txId) {
    return _lineBox.query(TransactionLineEntity_.transactionId.equals(txId)).build().find();
  }

  List<ContainerComponentEntity> getContainerComponents(int lineId) {
    return _compBox.query(ContainerComponentEntity_.transactionLineId.equals(lineId)).build().find();
  }

  Future<TransactionEntity?> getTransactionById(int id) async {
    return _txBox.get(id);
  }
}