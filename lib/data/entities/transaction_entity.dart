import 'package:objectbox/objectbox.dart';

enum TransactionType { sale, refund }

@Entity()
class TransactionEntity {
  @Id()
  int id = 0;

  String type;
  DateTime createdAt;
  double totalHT;
  double vatAmount;
  double totalTTC;
  String? receiptPath;

  TransactionEntity({
    required this.type,
    DateTime? createdAt,
    required this.totalHT,
    required this.vatAmount,
    required this.totalTTC,
    this.receiptPath,

  }) :createdAt = createdAt ?? DateTime.now();

}

