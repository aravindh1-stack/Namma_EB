import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/bill_model.dart';

class PdfService {
  static Future<Uint8List> generateBillPdf(BillModel bill) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Namma EB',
                          style: pw.TextStyle(
                            fontSize: 28,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                        pw.Text('Electricity Bill Receipt',
                            style: const pw.TextStyle(fontSize: 14)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Date: ${bill.dateTime.day}/${bill.dateTime.month}/${bill.dateTime.year}'),
                        pw.Text('Bill ID: ${bill.id.substring(0, 8).toUpperCase()}'),
                      ],
                    ),
                  ],
                ),
                pw.Divider(height: 32, thickness: 1, color: PdfColors.grey400),

                // Connection details
                pw.Text('Connection Information',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Connection Name:'),
                    pw.Text(bill.connectionName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                if (bill.serviceNumber != null) ...[
                  pw.SizedBox(height: 6),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Service Number / Phone:'),
                      pw.Text(bill.serviceNumber!, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tariff Category:'),
                    pw.Text(bill.tariffType, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Divider(height: 32, thickness: 1, color: PdfColors.grey400),

                // Consumption Summary
                pw.Text('Consumption & Charges',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total Units Consumed:'),
                    pw.Text('${bill.units} Units',
                        style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Divider(height: 24, thickness: 0.5, color: PdfColors.grey300),

                // Slab Breakdown list
                pw.Text('Tariff Slab Breakdown:',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                ...bill.breakDownLines.map((line) {
                  final cleanedLine = line.replaceAll('₹', 'Rs.');
                  return pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 4),
                    child: pw.Text(cleanedLine, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800)),
                  );
                }),

                pw.Divider(height: 32, thickness: 1, color: PdfColors.grey400),

                // Total
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('NET BILL AMOUNT:',
                        style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Rs. ${bill.billAmount.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green800,
                        )),
                  ],
                ),

              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> downloadOrPrintBill(BillModel bill) async {
    final pdfBytes = await generateBillPdf(bill);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'Namma_EB_Bill_${bill.id.substring(0, 6)}.pdf',
    );
  }

  static Future<void> shareBill(BillModel bill) async {
    final pdfBytes = await generateBillPdf(bill);
    final file = XFile.fromData(
      pdfBytes,
      mimeType: 'application/pdf',
      name: 'Namma_EB_Bill_${bill.id.substring(0, 6)}.pdf',
    );
    await Share.shareXFiles(
      [file],
      subject: 'Namma EB Bill Receipt',
      text: 'Here is my electricity bill receipt from Namma EB.',
    );
  }
}
