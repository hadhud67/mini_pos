import 'package:objectbox/objectbox.dart';

@Entity()
class CategoryEntity {
  @Id()
  int id=0;

  String name;

  int? colorHex;
  String? iconName;

  CategoryEntity({

    required this.name,
    this.colorHex,
    this.iconName,

  });



}