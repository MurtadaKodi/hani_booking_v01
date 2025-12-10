

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> exportBookingsToPDF(List bookings) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "تقرير الحجوزات",
                style: pw.TextStyle(
                  fontSize: 26,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text("إجمالي الحجوزات: ${bookings.length}",
                  style: pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 20),

              // ignore: deprecated_member_use
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(),
                headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
                headers: ["الاسم", "الإيميل", "التاريخ", "الوقت"],
                data: bookings.map((b) {
                  return [
                    b["name"],
                    b["email"],
                    b["date"],
                    b["time"],
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
