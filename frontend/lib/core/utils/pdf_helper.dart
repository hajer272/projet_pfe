import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfHelper {
  static Future<String?> _savePdfToDownloads(List<int> bytes, String filename) async {
    try {
      if (Platform.isAndroid) {
        await Permission.storage.request();
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (await downloadsDir.exists()) {
          final file = File('${downloadsDir.path}/$filename');
          await file.writeAsBytes(bytes);
          return file.path;
        }
        final extDir = await getExternalStorageDirectory();
        if (extDir != null) {
          final file = File('${extDir.path}/$filename');
          await file.writeAsBytes(bytes);
          return file.path;
        }
      }
      final appDir = await getApplicationDocumentsDirectory();
      final file = File('${appDir.path}/$filename');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      debugPrint('Erreur sauvegarde PDF: $e');
      return null;
    }
  }

  /// Retourne le chemin du fichier sauvegardé, ou null en cas d'échec.
  static Future<String?> generateAndPrintPrescription({
    required String patientName,
    required String doctorName,
    required String ordonnanceContent,
    required String medicamentsContent,
  }) async {
    final doc = pw.Document();
    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());

    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Dr. $doctorName',
                          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 5),
                      pw.Text('Cabinet Medical', style: const pw.TextStyle(fontSize: 16)),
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
              pw.Text('Patient : $patientName',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text('ORDONNANCE',
                    style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        decoration: pw.TextDecoration.underline)),
              ),
              pw.SizedBox(height: 30),
              pw.Text('Medicaments actuels :',
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(
                medicamentsContent.isEmpty ? 'Aucun medicament' : medicamentsContent,
                style: const pw.TextStyle(fontSize: 14),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Prescription :',
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text(
                ordonnanceContent.isEmpty ? 'Aucune prescription' : ordonnanceContent,
                style: const pw.TextStyle(fontSize: 14),
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text('Signature & Cachet',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 60),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final bytes = await doc.save();
    final filename = 'Ordonnance_${patientName.replaceAll(' ', '_')}.pdf';
    final savedPath = await _savePdfToDownloads(bytes, filename);

    if (savedPath == null) {
      // Fallback : partager si la sauvegarde échoue
      await Printing.sharePdf(bytes: bytes, filename: filename);
      return null;
    }

    return savedPath;
  }
}
