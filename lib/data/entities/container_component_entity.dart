import 'package:objectbox/objectbox.dart';

@Entity()
class ContainerComponentEntity {
  int id=0;
  int transactionLineId;
  int itemId;
  double ratio;

  ContainerComponentEntity({
    required this.transactionLineId,
    required this.itemId,
    required this.ratio,
  });


}