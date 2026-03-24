
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/categories_page.dart';
import '../ui/items_page.dart';
import '../ui/item_form_page.dart';
import '../ui/pos_page.dart';
import '../ui/reports_page.dart';
import '../ui/receipt_page.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) => '/pos',
    ),
    GoRoute(
      path: '/pos',
      name: 'pos',
      builder: (context, state) => const PosPage(),
    ),
    GoRoute(
      path: '/categories',
      name: 'categories',
      builder: (context, state) => const CategoriesPage(),
    ),

    GoRoute(
      path: '/items',
      name: 'items',
      builder: (context, state) => const ItemsPage(),
      routes: [

        GoRoute(
          path: 'new',
          name: 'new-item',
          builder: (context, state) => const ItemFormPage(),
        ),
        GoRoute(
          path: ':id/edit',
          name: 'edit-item',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ItemFormPage(itemId: id);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/reports',
      name: 'reports',
      builder: (context, state) => const ReportsPage(),
      routes: [

        GoRoute(
          path: 'details/:reportId',
          name: 'report-details',
          builder: (context, state) {
            final reportId = int.parse(state.pathParameters['reportId']!);
            return Container();
          },
        ),
      ],
    ),
    GoRoute(
      path: '/receipt/:transactionId',
      name: 'receipt',
      builder: (context, state) {
        final txId = int.parse(state.pathParameters['transactionId']!);
        return ReceiptPage(transactionId: txId);
      },
    ),
  ],
  initialLocation: '/pos',
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Route not found: ${state.uri}'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/pos'),
            child: const Text('Go to POS'),
          ),
        ],
      ),
    ),
  ),
);