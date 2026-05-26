import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfGenerator {
  static Future<void> generateAppointmentPdf(Map<String, dynamic> apt) async {
    final pdf = pw.Document();//conteneur du pdf

    final doctor = apt['doctor'];
    final patient = apt['patient'];
    final date = apt['appointmentDate']?.toString().split('T')[0] ?? "N/A";
    final time = apt['time_slot']?['startTime']?.toString().substring(0, 5) ?? "N/A";
    //gestion des noms manquants
    final String doctorName = doctor?['nom'] ?? (doctor?['user']?['username'] ?? 'Médecin');
    final String patientName = patient?['nom'] ?? (patient?['user']?['username'] ?? 'Patient');

    pdf.addPage(//nzid page a4
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {//le contenu de la page
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              //Header avec Logo Texte
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("DR. ${doctorName.toUpperCase()}", 
                        style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text(doctor?['specialite'] ?? "Médecine Générale", 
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

              // Title principal
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(12),
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                child: pw.Center(
                  child: pw.Text("Dossier médical", 
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)
                  ),
                ),
              ),
              pw.SizedBox(height: 30),

              // Patient & Appointment Info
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
                        pw.Text("RÉFÉRENCE : RDV-${apt['id']}", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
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

              // Observation Section
              pw.Text("OBSERVATIONS MÉDICALES", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.Text(apt['notes'] ?? "Le patient a été reçu pour une consultation de routine. Pas de symptômes alarmants signalés.", 
                style: const pw.TextStyle(fontSize: 12, height: 1.5)),

              pw.SizedBox(height: 30),

              // Prescription Section
              pw.Text("PRESCRIPTION / RECOMMANDATIONS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.Bullet(text: "Suivi régulier de la tension artérielle.", style: const pw.TextStyle(fontSize: 11)),
              pw.Bullet(text: "Hydratation adéquate et repos.", style: const pw.TextStyle(fontSize: 11)),
              pw.Bullet(text: "Prochain RDV de contrôle dans 3 mois.", style: const pw.TextStyle(fontSize: 11)),

              pw.Spacer(),//pousse le footer en bas de la page

              // Footer
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Document généré le ${DateTime.now().toString().split(' ')[0]}", 
                        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
                     
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(
                        height: 50,
                        width: 100,
                        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, style: pw.BorderStyle.dashed)),
                        child: pw.Center(child: pw.Text("Cachet & Signature", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey400))),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(//affiche le pdf dans le viewer
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "Compte_Rendu_${patientName.replaceAll(' ', '_')}.pdf",
    );
  }

  static Future<void> generateFullMedicalRecordPdf({
    required Map<String, dynamic> patient,
    required Map<String, dynamic> record,
    required List<dynamic> appointments,
  }) async {
    final pdf = pw.Document();
    final String patientName = patient['nom'] ?? "Patient";
    final nowStr = DateTime.now().toString().split(' ')[0];

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("DOSSIER MÉDICAL COMPLET", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                pw.Text("Date: $nowStr", style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
            pw.Divider(thickness: 1, color: PdfColors.blue900),
            pw.SizedBox(height: 10),
          ],
        ),
        build: (pw.Context context) => [
          // Informations Patient
          pw.Header(level: 0, child: pw.Text("Informations Personnelles")),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Text("Nom: $patientName", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
              pw.Expanded(child: pw.Text("Téléphone: ${patient['telephone'] ?? 'N/A'}")),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Text("Adresse: ${patient['adresse'] ?? 'N/A'}"),
          
          pw.SizedBox(height: 20),
          pw.Header(level: 0, child: pw.Text("Données Cliniques Générales")),
          pw.Bullet(text: "Allergies: ${record['allergies'] ?? 'Aucune'}", style: const pw.TextStyle(fontSize: 12)),
          pw.Bullet(text: "Historique: ${record['historique'] ?? 'Néant'}", style: const pw.TextStyle(fontSize: 12)),
          pw.Bullet(text: "Médicaments actuels: ${record['medicaments'] ?? 'Aucun'}", style: const pw.TextStyle(fontSize: 12)),
          
          pw.SizedBox(height: 20),
          pw.Header(level: 0, child: pw.Text("Historique des Consultations")),
          
          if (appointments.isEmpty)
            pw.Text("Aucune consultation enregistrée.", style: pw.TextStyle(fontStyle: pw.FontStyle.italic))
          else
            ...appointments.map((apt) {
              final date = apt['appointmentDate']?.toString().split('T')[0] ?? "N/A";
              final doctor = apt['doctor']?['nom'] ?? "Médecin";
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 15),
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
                        pw.Text("Date: $date", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text("Dr. $doctor", style: pw.TextStyle(color: PdfColors.blue800)),
                      ],
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text("Motif/Notes: ${apt['ordonnance'] ?? 'Consultation terminée'}", style: const pw.TextStyle(fontSize: 11)),
                  ],
                ),
              );
            }).toList(),
        ],
        footer: (pw.Context context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text("Page ${context.pageNumber} sur ${context.pagesCount}", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "Dossier_Medical_${patientName.replaceAll(' ', '_')}.pdf",
    );
  }
}
