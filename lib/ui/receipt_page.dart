import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../data/entities/transaction_entity.dart';
import '../data/entities/transaction_line_entity.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../providers/pos_provider.dart';
import '../providers/receipt_provider.dart';
import '../theme/app_theme.dart';

class ReceiptPage extends StatelessWidget {
  final int transactionId;
  const ReceiptPage({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Receipt'),
        elevation: 0,
        actions: [
          Consumer<ReceiptProvider>(
            builder: (context, receiptProvider, _) {
              return IconButton(
                icon: receiptProvider.isProcessing
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.picture_as_pdf),
                onPressed: receiptProvider.isProcessing
                    ? null
                    : () => _print_Receipt(context),
              );
            },
          ),
          Consumer<ReceiptProvider>(
            builder: (context, receiptProvider, _) {
              return IconButton(
                icon: const Icon(Icons.share),
                onPressed: receiptProvider.isProcessing
                    ? null
                    : () => _share_Receipt(context),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<TransactionEntity?>(
        future: _getTransaction(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading receipt...'),
                ],
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Transaction not found: #$transactionId',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/pos'),
                    child: const Text('Back to POS'),
                  ),
                ],
              ),
            );
          }

          return _build_Receipt_Content(context, snapshot.data!);
        },
      ),
    );
  }

  Future<TransactionEntity?> _getTransaction(BuildContext context) {
    final txRepo = context.read<POSProvider>().transactionRepository;
    return txRepo.getTransactionById(transactionId);
  }

  Future<List<TransactionLineEntity>> _getTransactionLines(BuildContext context, int txId) async {
    final txRepo = context.read<POSProvider>().transactionRepository;
    return txRepo.getTransactionLines(txId);
  }

  Widget _build_Receipt_Content(BuildContext context, TransactionEntity transaction) {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');
    final isRefund = transaction.type == 'refund';

    return FutureBuilder<List<TransactionLineEntity>>(
      future: _getTransactionLines(context, transaction.id),
      builder: (context, linesSnapshot) {
        if (linesSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final lines = linesSnapshot.data ?? [];
        final txRepo = context.read<POSProvider>().transactionRepository;
        final itemRepo = context.read<POSProvider>().itemRepository;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _build_Receipt_Header(transaction, isRefund),
                  _build_Receipt_Body(transaction, lines, dateFormat, txRepo, itemRepo),
                  _build_Receipt_Footer(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _build_Receipt_Header(TransactionEntity transaction, bool isRefund) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isRefund ? Colors.orange : AppTheme.primaryColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isRefund ? Icons.undo : Icons.receipt_long,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isRefund ? 'Refund Processed' : 'Payment Successful',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Transaction #${transaction.id}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_Receipt_Body(
      TransactionEntity transaction,
      List<TransactionLineEntity> lines,
      DateFormat dateFormat,
      TransactionRepository txRepo,
      ItemRepository itemRepo,
      ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mini POS Store',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text('Main Street', style: TextStyle(fontSize: 12)),
                    Text('City', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              Text(
                dateFormat.format(transaction.createdAt),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const Divider(height: 32),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text('Price', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          ...lines.map((line) => _build_Receipt_Item(line, txRepo, itemRepo)),
          const Divider(height: 24),
          _build_Total_Row('Subtotal HT', transaction.totalHT),
          const SizedBox(height: 8),
          _build_Total_Row('VAT (11%)', transaction.vatAmount),
          const SizedBox(height: 8),
          _build_Total_Row('Total TTC', transaction.totalTTC, isTotal: true),
        ],
      ),
    );
  }

  Widget _build_Receipt_Item(
      TransactionLineEntity line,
      TransactionRepository txRepo,
      ItemRepository itemRepo,
      ) {
    if (line.kind == 'normal') {
      final item = itemRepo.getById(line.itemId ?? 0);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 2,
              child: Text(item?.name ?? 'Item ${line.itemId}', style: const TextStyle(fontSize: 13)),
            ),
            SizedBox(
              width: 50,
              child: Text(
                'x${line.qty.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(
              width: 70,
              child: Text(
                '\$${line.lineTotalHT.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      );
    }

    final components = txRepo.getContainerComponents(line.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  'Container',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  'x${line.qty.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 70,
                child: Text(
                  '\$${line.lineTotalHT.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        ...components.map((comp) {
          final item = itemRepo.getById(comp.itemId);
          return Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    '• ${item?.name ?? 'Item'} (${comp.ratio})',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ),
                const SizedBox(width: 50),
                SizedBox(
                  width: 70,
                  child: Text(
                    '\$${(comp.ratio * (item?.priceHT ?? 0) * line.qty).toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _build_Total_Row(String label, double amount, {bool isTotal = false}) {
    final isRefund = amount < 0;
    final displayAmount = amount.abs();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isRefund ? '$label (Refund)' : label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey.shade600,
          ),
        ),
        Text(
          '${isRefund ? '-' : ''}\$${displayAmount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal
                ? (isRefund ? Colors.orange : AppTheme.primaryColor)
                : (isRefund ? Colors.orange.shade700 : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _build_Receipt_Footer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: const Text('Close'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => context.go('/pos'),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('New Sale'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _print_Receipt(BuildContext context) async {
    try {
      final receiptProvider = context.read<ReceiptProvider>();
      final tx = await _getTransaction(context);
      if (tx == null) return;
      await receiptProvider.printReceipt(tx);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error printing PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _share_Receipt(BuildContext context) async {
    try {
      final receiptProvider = context.read<ReceiptProvider>();
      final tx = await _getTransaction(context);
      if (tx == null) return;
      await receiptProvider.share(tx);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing receipt: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
