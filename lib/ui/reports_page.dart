
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/reports_provider.dart';
import '../providers/item_provider.dart';
import '../theme/app_theme.dart';


class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/pos'),
          tooltip: 'Back to POS',
        ),
        title: const Text('Reports'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ReportsProvider>().loadReports();
        },
        child: Consumer2<ReportsProvider, ItemProvider>(
          builder: (context, reportsProvider, itemProvider, child) {
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [

                Consumer<ReportsProvider>(
                  builder: (context, rp, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.shade100, blurRadius: 6, offset: const Offset(0,2)),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.storage, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text('DB transactions: ${rp.totalTransactionsCount}'),
                          const Spacer(),
                          Text('Last: ${rp.transactionDates.isNotEmpty ? rp.transactionDates.last.split("T").first : '-'}', style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            Text('Today', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                            const SizedBox(height: 4),
                            Text('\$${reportsProvider.todayTotalTTC.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            Text('${reportsProvider.todayTransactions} tx', style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            Text('Yesterday', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                            const SizedBox(height: 4),
                            Text('\$${reportsProvider.yesterdayTotalTTC.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            Text('${reportsProvider.yesterdayTransactions} tx', style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),


                Row(
                  children: [
                    Expanded(
                      child: _build_Summary_Card(
                        title: "Today's Total",
                        amount: reportsProvider.todayTotalTTC,
                        subtitle: '${reportsProvider.todayTransactions} transactions',
                        icon: Icons.trending_up,
                        color: AppTheme.primaryColor,
                        date: DateTime.now(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _build_Summary_Card(
                        title: "Yesterday",
                        amount: reportsProvider.yesterdayTotalTTC,
                        subtitle: '${reportsProvider.yesterdayTransactions} transactions',
                        icon: Icons.history,
                        color: AppTheme.secondaryColor,
                        date: DateTime.now().subtract(const Duration(days: 1)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),





                _build_TopItems_Section(
                  'Top Selling Items Today',
                  reportsProvider.topItemsToday,
                  itemProvider,
                ),
                const SizedBox(height: 24),
                _build_TopItems_Section(
                  'Top Selling Items Yesterday',
                  reportsProvider.topItemsYesterday,
                  itemProvider,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _build_Summary_Card({
    required String title,
    required double amount,
    required String subtitle,
    required IconData icon,
    required Color color,
    required DateTime date,
  }) {

    final darkColor = color.withValues(alpha: 0.7);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.95),
            darkColor.withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                Text(
                  '${_monthShort(date.month)} ${date.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _build_TopItems_Section(
      String title,
      List<Map<String, dynamic>> items,
      ItemProvider itemProvider,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Top ${items.length}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No sales data available',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            )
          else
            ...List.generate(items.length, (index) {
              final item = items[index];


              String itemName = 'Unknown Item';
              try {
                final foundItem = itemProvider.items.firstWhere(
                      (i) => i.id == item['itemId'],
                );
                itemName = foundItem.name;
              } catch (e) {
                itemName = 'Item #${item['itemId']}';
              }

              final quantity = item['qty'] as double;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${quantity.toStringAsFixed(0)} units sold',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${((quantity / items.fold(0.0, (sum, i) => sum + (i['qty'] as double))) * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
