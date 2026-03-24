
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'data/repositories/item_repository.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'utils/initial_data.dart';
import 'objectbox.g.dart';
import 'objectbox.dart';
import 'data/entities/item_entity.dart';
import 'data/entities/category_entity.dart';
import 'data/entities/transaction_entity.dart';
import 'data/entities/transaction_line_entity.dart';
import 'data/entities/container_component_entity.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await initObjectBox();

    final itemBox = store.box<ItemEntity>();
    final categoryBox = store.box<CategoryEntity>();
    final txBox = store.box<TransactionEntity>();
    final lineBox = store.box<TransactionLineEntity>();
    final compBox = store.box<ContainerComponentEntity>();


    final itemRepo = ItemRepository(itemBox);
    final categoryRepo = CategoryRepository(categoryBox);
    final txRepo = TransactionRepository(txBox, lineBox, compBox);


    await InitialData.loadInitialData(categoryRepo, itemRepo);

    runApp(MyApp(
      itemRepo: itemRepo,
      categoryRepo: categoryRepo,
      txRepo: txRepo,
    ));
  } catch (e) {
    print('Error initializing ObjectBox: $e');

  }
}