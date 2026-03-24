import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../data/entities/transaction_entity.dart';
import '../data/repositories/transaction_repository.dart';

class PdfService {
  final TransactionRepository _repo;

  PdfService(this._repo);

  Future<Uint8List> buildReceiptBytes(TransactionEntity tx) async {
    final pdf = pw.Document();

    final lines = _repo.getTransactionLines(tx.id);

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("My Store", style: pw.TextStyle(fontSize: 20)),
              pw.Text("Date: ${tx.createdAt}"),
              pw.Text("Receipt #${tx.id}"),
              pw.SizedBox(height: 20),
              pw.Text("Items:"),
              ...lines.map((line) {
                if (line.kind == "normal") {
                  return pw.Text(
                      "${line.qty} × Item ${line.itemId} = ${line.lineTotalHT.toStringAsFixed(2)} HT");
                } else {
                  final comps = _repo.getContainerComponents(line.id);
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Container (HT: ${line.lineTotalHT.toStringAsFixed(2)})"),
                      ...comps.map((c) => pw.Padding(
                        padding: const pw.EdgeInsets.only(left: 20),
                        child: pw.Text(" - ${c.ratio} × Item ${c.itemId}"),
                      )),
                    ],
                  );
                }
              }),
              pw.Divider(),
              pw.Text("Subtotal HT: ${tx.totalHT.toStringAsFixed(2)}"),
              pw.Text("VAT 11%: ${tx.vatAmount.toStringAsFixed(2)}"),
              pw.Text("Total TTC: ${tx.totalTTC.toStringAsFixed(2)}"),
              pw.SizedBox(height: 20),
              pw.Text("Thank you for your purchase!"),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  Future<String> generateReceipt(TransactionEntity tx) async {
    final bytes = await buildReceiptBytes(tx);


    final directory = await getApplicationDocumentsDirectory();
    final fileName = "receipt_${tx.id}.pdf";
    final filePath = "${directory.path}/$fileName";
    final file = File(filePath);


    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);

    return filePath;
  }
}
