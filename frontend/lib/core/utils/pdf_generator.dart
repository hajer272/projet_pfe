import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfGenerator {

  /// Sauvegarde les bytes PDF directement dans le dossier Downloads de l'appareil.
  /// Retourne le chemin du fichier sauvegardé, ou null en cas d'échec.
  static Future<String?> _savePdfToDownloads(List<int> bytes, String filename) async {
    try {
      if (Platform.isAndroid) {
        // Demander la permission d'écriture (nécessaire pour Android < 10)
        await Permission.storage.request();
        
        // Sur Android 10+ (API 29+), les dossiers publics sont accessibles sans permission
        // On essaie directement le dossier Downloads
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (await downloadsDir.exists()) {
          final file = File('${downloadsDir.path}/$filename');
          await file.writeAsBytes(bytes);
          return file.path;
        }

        // Fallback: dossier externe de l'application
        final extDir = await getExternalStorageDirectory();
        if (extDir != null) {
          final file = File('${extDir.path}/$filename');
          await file.writeAsBytes(bytes);
          return file.path;
        }
      }

      // Fallback universel: dossier documents de l'application
      final appDir = await getApplicationDocumentsDirectory();
      final file = File('${appDir.path}/$filename');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      debugPrint('Erreur sauvegarde PDF: $e');
      return null;
    }
  }

  static Future<void> generateAppointmentPdf(Map<String, dynamic> apt) async {
    final pdf = pw.Document();

    final doctor = apt['doctor'] ?? apt['docteur'];
    final patient = apt['patient'];
    final date = apt['appointmentDate']?.toString().split('T')[0]
        ?? apt['date_rendez_vous']?.toString().split('T')[0]
        ?? "N/A";
    final slot = apt['time_slot'] ?? apt['creneau_horaire'];
    final time = slot?['startTime']?.toString().substring(0, 5) ?? "N/A";

    final String doctorName = apt['doctorName']
        ?? doctor?['nom']
        ?? doctor?['user']?['username']
        ?? 'Medecin';
    final String patientName = patient?['nom']
        ?? patient?['user']?['username']
        ?? 'Patient';
    final String specialite = apt['specialite']
        ?? doctor?['specialite']
        ?? 'Medecine Generale';

    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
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
                      pw.Text("DR. ${doctorName.toUpperCase()}",
                          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text(specialite,
                          style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("CLINIQUE",
                          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text("Contact: +216 12345678", style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 1.5, color: PdfColors.blue900),
              pw.SizedBox(height: 30),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                child: pw.Center(
                  child: pw.Text("Dossier medical",
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("PATIENT :", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: PdfColors.grey700)),
                        pw.SizedBox(height: 4),
                        pw.Text(patientName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 15),
                        pw.Text("TYPE DE RDV :", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: PdfColors.grey700)),
                        pw.Text(apt['type']?.toString().toUpperCase() ?? "NORMAL"),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("REFERENCE : RDV-${apt['id']}", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
                        pw.SizedBox(height: 10),
                        pw.Text("Date : $date", style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
                        pw.Text("Heure : $time", style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 20),
              pw.Text("OBSERVATIONS MEDICALES", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.Text(
                apt['notes']?.isNotEmpty == true
                    ? apt['notes']
                    : "Le patient a ete recu pour une consultation. Aucune observation particuliere.",
                style: const pw.TextStyle(fontSize: 12, height: 1.5),
              ),
              pw.SizedBox(height: 30),
              pw.Text("PRESCRIPTION / RECOMMANDATIONS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.Text(
                apt['ordonnance']?.isNotEmpty == true
                    ? apt['ordonnance']
                    : "Aucune prescription renseignee.",
                style: const pw.TextStyle(fontSize: 12, height: 1.5),
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Document genere le ${DateTime.now().toString().split(' ')[0]}",
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                  pw.Container(
                    height: 50,
                    width: 100,
                    decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey400, style: pw.BorderStyle.dashed)),
                    child: pw.Center(
                        child: pw.Text("Cachet & Signature",
                            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey400))),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    final filename = "Compte_Rendu_${patientName.replaceAll(' ', '_')}.pdf";
    final savedPath = await _savePdfToDownloads(bytes, filename);

    if (savedPath == null) {
      // Fallback : partager si la sauvegarde échoue
      await Printing.sharePdf(bytes: bytes, filename: filename);
    }
  }

  /// Retourne le chemin du fichier sauvegardé, ou null en cas d'échec.
  /// Permet à l'appelant d'afficher un message à l'utilisateur.
  static Future<String?> generateFullMedicalRecordPdf({
    required Map<String, dynamic> patient,
    required Map<String, dynamic> record,
    required List<dynamic> appointments,
  }) async {
    final pdf = pw.Document();
    final String patientName = patient['nom'] ?? patient['user']?['username'] ?? "Patient";
    final String telephone = patient['telephone'] ?? 'N/A';
    final String adresse = patient['adresse'] ?? 'N/A';
    final nowStr = DateTime.now().toString().split(' ')[0];

    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        header: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("DOSSIER MEDICAL COMPLET",
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                pw.Text("Date: $nowStr", style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Divider(thickness: 1, color: PdfColors.blue900),
            pw.SizedBox(height: 10),
          ],
        ),
        build: (pw.Context context) => [
          pw.Header(level: 0, child: pw.Text("Informations Personnelles")),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Text("Nom: $patientName",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
              pw.Expanded(child: pw.Text("Tel: $telephone")),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Text("Adresse: $adresse"),

          pw.SizedBox(height: 20),
          pw.Header(level: 0, child: pw.Text("Donnees Cliniques Generales")),

          pw.Bullet(
            text: "Allergies: ${(record['allergies'] ?? '').isNotEmpty ? record['allergies'] : 'Aucune'}",
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.Bullet(
            text: "Historique: ${(record['historique'] ?? '').isNotEmpty ? record['historique'] : 'Neant'}",
            style: const pw.TextStyle(fontSize: 12),
          ),
          pw.Bullet(
            text: "Medicaments: ${(record['medicaments'] ?? '').isNotEmpty ? record['medicaments'] : 'Aucun'}",
            style: const pw.TextStyle(fontSize: 12),
          ),

          if ((record['ordonnance'] ?? '').isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Header(level: 1, child: pw.Text("Derniere Ordonnance")),
            pw.Text(record['ordonnance'], style: const pw.TextStyle(fontSize: 12, height: 1.5)),
          ],

          if ((record['analyses'] ?? '').isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Header(level: 1, child: pw.Text("Analyses")),
            pw.Text(record['analyses'], style: const pw.TextStyle(fontSize: 12, height: 1.5)),
          ],

          if ((record['radios'] ?? '').isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Header(level: 1, child: pw.Text("Radiographies")),
            pw.Text(record['radios'], style: const pw.TextStyle(fontSize: 12, height: 1.5)),
          ],

          pw.SizedBox(height: 20),
          pw.Header(level: 0, child: pw.Text("Historique des Consultations")),

          if (appointments.isEmpty)
            pw.Text("Aucune consultation enregistree.",
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic))
          else
            ...appointments.map((apt) {
              final date = apt['appointmentDate']?.toString().split('T')[0]
                  ?? apt['date_rendez_vous']?.toString().split('T')[0]
                  ?? "N/A";
              final docteur = apt['docteur'] ?? apt['doctor'];
              final doctor = apt['doctorName']
                  ?? docteur?['nom']
                  ?? docteur?['user']?['username']
                  ?? "Medecin";
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("Date: $date",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Dr. $doctor",
                            style: pw.TextStyle(color: PdfColors.blue800)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Notes: ${(apt['ordonnance'] ?? apt['notes'] ?? '').isNotEmpty ? (apt['ordonnance'] ?? apt['notes']) : 'Consultation terminee'}",
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              );
            }),
        ],
        footer: (pw.Context context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            "Page ${context.pageNumber} sur ${context.pagesCount}",
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
          ),
        ),
      ),
    );

    final bytes = await pdf.save();
    final filename = "Dossier_Medical_${patientName.replaceAll(' ', '_')}.pdf";
    final savedPath = await _savePdfToDownloads(bytes, filename);

    if (savedPath == null) {
      // Fallback : partager si la sauvegarde échoue
      await Printing.sharePdf(bytes: bytes, filename: filename);
      return null;
    }

    return savedPath;
  }
}
