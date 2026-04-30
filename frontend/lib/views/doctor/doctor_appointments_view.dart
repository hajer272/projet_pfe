import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/services/appointment/appointment_service.dart';
import 'package:projet_pfe/services/chat/firebase_chat_service.dart';
import 'package:projet_pfe/views/chat/patient_doctor_chat_screen.dart';
import 'package:projet_pfe/views/medical_record/medical_record_view.dart';


class DoctorAppointmentsView extends StatefulWidget {
  const DoctorAppointmentsView({super.key});

  @override
  State<DoctorAppointmentsView> createState() => _DoctorAppointmentsViewState();
}

class _DoctorAppointmentsViewState extends State<DoctorAppointmentsView> {
  final AppointmentService _appointmentService = AppointmentService();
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
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Mes Rendez-vous Patient"),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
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

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 15),
                  const Text("Aucun rendez-vous pour le moment", style: TextStyle(color: Colors.grey, fontSize: 16)),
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
                final slot = apt['time_slot'];
                final status = apt['appointmentStatus'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: const Icon(Icons.person, color: Colors.blue),
                    ),
                    title: Text(
                      patient != null ? (patient['nom'] ?? patient['user']?['username'] ?? "Patient") : "Patient Inconnu",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                            const SizedBox(width: 5),
                            Text("${_formatDate(apt['appointmentDate'])} à ${_formatTime(slot?['startTime'])}"),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(color: _getStatusColor(status), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(apt['type'] ?? "normal", style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (status == 'ACTIVATED')
                          IconButton(
                            icon: const Icon(Icons.folder_shared, color: Colors.blue),
                            tooltip: "Dossier Médical",
                            onPressed: () {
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
                            },
                          ),
                        if (status == 'CONFIRMED') 
                          ElevatedButton(
                            onPressed: () => _activateConsultation(apt),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                            child: const Text("Activer"),
                          )
                        else if (status == 'ACTIVATED')
                          IconButton(
                            icon: const Icon(Icons.chat, color: Colors.green),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PatientDoctorChatScreen(
                                    conversationId: apt['id'].toString(),
                                    senderId: apt['doctor']['id'].toString(),
                                    receiverName: patient['nom'] ?? "Patient",
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () {
                      if (status == 'ACTIVATED') {
                         Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PatientDoctorChatScreen(
                              conversationId: apt['id'].toString(),
                              senderId: apt['doctor']['id'].toString(),
                              receiverName: patient['nom'] ?? "Patient",
                            ),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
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
      // 1. Créer la conversation dans Firebase
      final chatService = FirebaseChatService();
      final patient = activatedData['patient'];
      final doctor = activatedData['doctor'];

      await chatService.createOrGetConversation(
        appointmentId: id,
        patientId: patient['id'].toString(),
        doctorId: doctor['id'].toString(),
        patientName: patient['nom'] ?? "Patient",
        doctorName: doctor['nom'] ?? "Docteur",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Consultation activée et Dossier Médical créé !")),
      );
      
      _loadAppointments();

      // 2. Rediriger vers le Chat
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDoctorChatScreen(
              conversationId: id,
              senderId: doctor['id'].toString(),
              receiverName: patient['nom'] ?? "Patient",
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Erreur lors de l'activation.")),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'CONFIRMED': return Colors.green;
      case 'CANCELLED': return Colors.red;
      case 'PENDING': return Colors.orange;
      default: return Colors.grey;
    }
  }
}
