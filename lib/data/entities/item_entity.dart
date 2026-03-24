import'package:objectbox/objectbox.dart';


@Entity()
class ItemEntity {
  int id = 0;

  String name;
  String? sku;
  int categoryId;
  double priceHT;
  bool isActive;
  DateTime createdAt;

  ItemEntity({
    required this.name,
    this.sku,
    required this.categoryId,
    required this.priceHT,
    this.isActive = true,
    DateTime?createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
