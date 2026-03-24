
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/router.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../providers/pos_provider.dart';
import '../providers/item_provider.dart';
import '../providers/category_provider.dart';
import '../providers/reports_provider.dart';
import '../providers/receipt_provider.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';

class MyApp extends StatelessWidget {
  final ItemRepository itemRepo;
  final CategoryRepository categoryRepo;
  final TransactionRepository txRepo;

  const MyApp({
    Key? key,
    required this.itemRepo,
    required this.categoryRepo,
    required this.txRepo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoryProvider(categoryRepo, itemRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ItemProvider(itemRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => POSProvider(txRepo, itemRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportsProvider(txRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ReceiptProvider(PdfService(txRepo)),
        ),
      ],
      child: MaterialApp.router(
        title: 'Mini POS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
