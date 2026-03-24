import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../data/entities/transaction_entity.dart';
import '../services/pdf_service.dart';

class ReceiptProvider extends ChangeNotifier {
  final PdfService _pdfService;
  bool _isProcessing = false;

  ReceiptProvider(this._pdfService);
  bool get isProcessing => _isProcessing;

  Future<String> generate(TransactionEntity tx) async {
    _isProcessing = true;
    notifyListeners();
    try {
      final path = await _pdfService.generateReceipt(tx);
      tx.receiptPath = path;
      return path;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> share(TransactionEntity tx) async {
    _isProcessing = true;
    notifyListeners();
    try {
      final bytes = await _pdfService.buildReceiptBytes(tx);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'receipt_${tx.id}.pdf',
      );
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> printReceipt(TransactionEntity tx) async {
    _isProcessing = true;
    notifyListeners();
    try {
      await Printing.layoutPdf(
        onLayout: (_) => _pdfService.buildReceiptBytes(tx),
        name: 'receipt_${tx.id}',
      );
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}
