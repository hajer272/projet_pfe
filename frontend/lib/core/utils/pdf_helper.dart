import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PdfHelper {
  static Future<void> generateAndPrintPrescription({
    required String patientName,
    required String doctorName,
    required String ordonnanceContent,
    required String medicamentsContent,
  }) async {
    final doc = pw.Document();

    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());

    // Fetch Unicode-supporting fonts
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(
            base: fontRegular,
            bold: fontBold,
          ),
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Dr. $doctorName', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 5),
                      pw.Text('Cabinet Médical', style: const pw.TextStyle(fontSize: 16)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Date : $dateStr', style: const pw.TextStyle(fontSize: 14)),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),

              // Patient Info
              pw.Text('Patient : $patientName', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 30),

              // Title
              pw.Center(
                child: pw.Text('ORDONNANCE', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
              ),
              pw.SizedBox(height: 30),

              // Medicaments list
              pw.Text('Médicaments actuels :', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(medicamentsContent.isEmpty ? 'Aucun médicament' : medicamentsContent, style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 20),

              // Ordonnance description
              pw.Text('Prescription :', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(ordonnanceContent.isEmpty ? 'Aucune prescription' : ordonnanceContent, style: const pw.TextStyle(fontSize: 14)),
              
              pw.Spacer(),

              // Footer Signature
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text('Signature & Cachet', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 60),
                    ]
                  )
                ]
              )
            ],
          );
        },
      ),
    );

    // Share / Save PDF
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'Ordonnance_$patientName.pdf',
    );
  }
}
