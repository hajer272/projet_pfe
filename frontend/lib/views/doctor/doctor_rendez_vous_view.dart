import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/services/rendez_vous/rendez_vous_service.dart';
import 'package:projet_pfe/core/utils/pdf_generator.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/chat_provider.dart';
import 'package:projet_pfe/providers/dossier_medical_provider.dart';
import 'package:projet_pfe/views/chat/patient_doctor_chat_screen.dart';
import 'package:projet_pfe/views/medical_record/medical_record_view.dart';


class DoctorRendezVousView extends StatefulWidget {
  const DoctorRendezVousView({super.key});

  @override
  State<DoctorRendezVousView> createState() => _DoctorRendezVousViewState();
}

class _DoctorRendezVousViewState extends State<DoctorRendezVousView> {
  final RendezVousService _appointmentService = RendezVousService();
  late Future<List<dynamic>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    setState(() {
      _appointmentsFuture = _appointmentService.getDoctorAppointments();
    });
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return "Date inconnue";
    try {
      final date = DateTime.parse(dateStr);
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;
      return "$day/$month/$year";
    } catch (e) {
      return dateStr.split('T')[0];
    }
  }

  String _formatTime(String? timeStr) {
    if (timeStr == null) return "";
    final parts = timeStr.split(':');
    if (parts.length >= 2) return "${parts[0]}:${parts[1]}";
    return timeStr;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text("Mes Rendez-vous"),
          backgroundColor: AppColors.primary_color,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "À faire", icon: Icon(Icons.pending_actions)),
              Tab(text: "Historique", icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: FutureBuilder<List<dynamic>>(
          future: _appointmentsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Erreur: ${snapshot.error}"));
            }

            final allAppointments = snapshot.data ?? [];
            
            final activeAppointments = allAppointments.where((app) {
              final status = app['statut_rendez_vous'] ?? app['appointmentStatus'] ?? 'PENDING';
              return status == 'PENDING' || status == 'CONFIRMED' || status == 'ACTIVATED' || status == 'REASSIGNED';
            }).toList();

            final historyAppointments = allAppointments.where((app) {
              final status = app['statut_rendez_vous'] ?? app['appointmentStatus'] ?? 'PENDING';
              return status == 'COMPLETED' || status == 'CANCELLED' || status == 'EXPIRED';
            }).toList();

            return TabBarView(
              children: [
                _buildAppointmentList(activeAppointments, "Aucun rendez-vous à faire"),
                _buildAppointmentList(historyAppointments, "Aucun historique pour le moment"),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppointmentList(List<dynamic> appointments, String emptyMessage) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 15),
            Text(emptyMessage, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadAppointments(),
      child: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final apt = appointments[index];
          final patient = apt['patient'];
          final slot = apt['creneau_horaire'] ?? apt['time_slot']; // backend returns creneau_horaire
          final status = apt['statut_rendez_vous'] ?? apt['appointmentStatus'] ?? 'PENDING';
          final paymentStatus = apt['statut_paiement'] ?? apt['paymentStatus'] ?? 'unpaid';

          return Card(
            margin: const EdgeInsets.only(bottom: 15),
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary_color.withOpacity(0.1),
                    child: const Icon(Icons.person, color: AppColors.primary_color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient != null ? (patient['nom'] ?? patient['user']?['username'] ?? "Patient") : "Patient Inconnu",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(apt['date_rendez_vous'] ?? apt['appointmentDate']),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (slot != null && slot['startTime'] != null) ...[
                              Text(" à ${_formatTime(slot['startTime'])}", 
                                style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500)
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getStatusLabel(status),
                                style: TextStyle(color: _getStatusColor(status), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(apt['type'] ?? "normal", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildActions(status, paymentStatus, apt, patient),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActions(String status, String paymentStatus, dynamic apt, dynamic patient) {
    if (status == 'ACTIVATED') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ElevatedButton(
            onPressed: () => _completeConsultation(apt),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(80, 32),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Terminer", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSmallIconButton(
                icon: Icons.chat_outlined,
                color: Colors.green,
                onPressed: () => _openChat(apt, patient),
              ),
              const SizedBox(width: 8),
              _buildSmallIconButton(
                icon: Icons.folder_open_outlined,
                color: AppColors.primary_color,
                onPressed: () => _openMedicalRecord(patient),
              ),
              const SizedBox(width: 8),
              _buildSmallIconButton(
                icon: Icons.picture_as_pdf_outlined,
                color: Colors.red.shade400,
                onPressed: () => _downloadFullPdf(apt),
              ),
            ],
          ),
        ],
      );
    } else if (status == 'CONFIRMED') {
      if (paymentStatus == 'paid') {
        return ElevatedButton(
          onPressed: () => _activateConsultation(apt),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            minimumSize: const Size(90, 36),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text("Activer", style: TextStyle(fontWeight: FontWeight.bold)),
        );
      } else {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.orange.shade100),
          ),
          child: const Text(
            "Attente paiement",
            style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        );
      }
    }
    return const Icon(Icons.chevron_right, color: Colors.grey);
  }

  Widget _buildSmallIconButton({required IconData icon, required Color color, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  void _openChat(dynamic apt, dynamic patient) async {
    final doctorObj = apt['docteur'] ?? apt['doctor'];
    final doctorId = doctorObj?['id']?.toString() ?? "";
    final patientId = patient?['id']?.toString() ?? "";
    
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.createOrGetConversation(
      appointmentId: apt['id'].toString(),
      patientId: patientId,
      doctorId: doctorId,
      patientName: patient?['nom'] ?? "Patient",
      doctorName: "Dr. ${doctorObj?['nom'] ?? 'Médecin'}",
      patientUid: patient?['firebase_uid'],
      doctorUid: doctorObj?['firebase_uid'],
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDoctorChatScreen(
          conversationId: apt['id'].toString(),
          senderId: "D_$doctorId",
          receiverName: patient?['nom'] ?? "Patient",
        ),
      ),
    );
  }

  void _openMedicalRecord(dynamic patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MedicalRecordView(
          patientId: patient['id'].toString(),
          patientName: patient['nom'] ?? "Patient",
          isDoctor: true,
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'PENDING': return 'En attente';
      case 'CONFIRMED': return 'Confirmé';
      case 'ACTIVATED': return 'En cours';
      case 'COMPLETED': return 'Terminé';
      case 'CANCELLED': return 'Annulé';
      case 'REASSIGNED': return 'Réassigné';
      case 'EXPIRED': return 'Expiré';
      default: return status;
    }
  }

  Future<void> _activateConsultation(Map<String, dynamic> apt) async {
    final id = apt['id'].toString();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final activatedData = await _appointmentService.activateAppointment(id);
    
    if (mounted) Navigator.pop(context);

    if (activatedData != null) {
      final patient = activatedData['patient'];
      final doctor = activatedData['docteur'] ?? activatedData['doctor'];

      if (patient != null && doctor != null) {
        // 1. Créer la conversation dans Firebase
        final chatProvider = context.read<ChatProvider>();
        print("DEBUG: Creating conversation for appointmentId=$id, patientId=${patient['id']}, doctorId=${doctor['id']}");

        await chatProvider.createOrGetConversation(
          appointmentId: id,
          patientId: patient['id'].toString(),
          doctorId: doctor['id'].toString(),
          patientName: patient['nom'] ?? "Patient",
          doctorName: doctor['nom'] ?? "Docteur",
          patientUid: patient['firebase_uid'] ?? patient['firebaseUid'],
          doctorUid: doctor['firebase_uid'] ?? doctor['firebaseUid'],
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Consultation activée et Dossier Médical créé !")),
        );
        
        _loadAppointments();

        // 2. Rediriger vers le Chat
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDoctorChatScreen(
              conversationId: id,
              senderId: "D_${doctor['id']}",
              receiverName: patient['nom'] ?? "Patient",
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Activation réussie mais données incomplètes.")),
        );
        _loadAppointments();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'activation.")),
      );
    }
  }

  Future<void> _completeConsultation(Map<String, dynamic> apt) async {
    final id = apt['id'].toString();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Terminer la consultation"),
        content: const Text("Voulez-vous clôturer cette consultation ? Elle sera archivée dans l'historique."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Terminer", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await _appointmentService.completeAppointment(id);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Consultation terminée et archivée.")),
      );
      _loadAppointments();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la finalisation.")),
      );
    }
  }

  Future<void> _downloadFullPdf(Map<String, dynamic> apt) async {
    final patient = apt['patient'];
    if (patient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Données patient introuvables pour générer le PDF."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🔄 Génération du dossier complet...")),
    );

    try {
      final recordProvider = context.read<DossierMedicalProvider>();
      await recordProvider.fetchPatientRecord(patient['id'].toString());
      final record = recordProvider.currentRecord;
      final allApts = await _appointmentsFuture;

      // Enrichir le patient avec toutes les données disponibles
      final enrichedPatient = {
        'nom': patient['nom'] ?? patient['user']?['username'] ?? 'Patient',
        'telephone': patient['telephone'] ?? '',
        'adresse': patient['adresse'] ?? '',
        ...Map<String, dynamic>.from(patient),
      };

      final savedPath = await PdfGenerator.generateFullMedicalRecordPdf(
        patient: enrichedPatient,
        record: record ?? {},
        appointments: allApts
            .where((a) => a['patient']?['id'] == patient['id'])
            .toList(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              savedPath != null
                  ? "✅ PDF téléchargé dans :\n$savedPath"
                  : "📤 PDF prêt à être partagé",
            ),
            backgroundColor: savedPath != null ? Colors.green : Colors.blue,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur PDF : $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'CONFIRMED': return Colors.green;
      case 'ACTIVATED': return Colors.orange;
      case 'COMPLETED': return AppColors.primary_color;
      case 'CANCELLED': return Colors.red;
      case 'PENDING': return Colors.teal;
      default: return Colors.grey;
    }
  }
}
