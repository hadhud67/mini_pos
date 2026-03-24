import'package:objectbox/objectbox.dart';

@Entity()
class TransactionLineEntity {
  int id = 0;
  int transactionId;
  String kind;
  int? itemId;
  double qty;
  double unitPriceHT;
  double lineTotalHT;

  TransactionLineEntity({
    required this.transactionId,
    required this.kind,
    this.itemId,
    required this.qty,
    required this.unitPriceHT,
    required this.lineTotalHT,
  });

}
