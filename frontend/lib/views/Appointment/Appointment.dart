import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/services/appointment/appointment_service.dart';
import 'package:projet_pfe/views/chat/patient_doctor_chat_screen.dart';

class Appointment extends StatefulWidget {
  const Appointment({super.key});

  @override
  State<Appointment> createState() => _AppointmentState();
}

class _AppointmentState extends State<Appointment> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AppointmentService _appointmentService = AppointmentService();
  late Future<List<dynamic>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAppointments();
  }

  void _loadAppointments() {
    setState(() {
      _appointmentsFuture = _appointmentService.getUserAppointments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
    // Format attendu: "HH:mm:ss.SSS" -> "HH:mm"
    final parts = timeStr.split(':');
    if (parts.length >= 2) return "${parts[0]}:${parts[1]}";
    return timeStr;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Mes Rendez-vous', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary_color,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [
            Tab(text: 'À venir'),
            Tab(text: 'Historique'),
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
          
          // Séparation des listes
          final upcoming = allAppointments.where((a) {
            final status = a['appointmentStatus'];
            return status == 'PENDING' || status == 'CONFIRMED' || status == 'ACTIVATED';
          }).toList();

          final history = allAppointments.where((a) {
            final status = a['appointmentStatus'];
            return status != 'PENDING' && status != 'CONFIRMED' && status != 'ACTIVATED';
          }).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAppointmentList(upcoming, isUpcoming: true),
              _buildAppointmentList(history, isUpcoming: false),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppointmentList(List<dynamic> items, {required bool isUpcoming}) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 15),
            Text(
              isUpcoming ? "Aucun rendez-vous à venir" : "Aucun historique",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 18),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadAppointments(),
      child: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final apt = items[index];
          final doctor = apt['doctor'];
          final slot = apt['time_slot'];
          final status = apt['appointmentStatus'];
          final aptId = apt['id'].toString();

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                // Future: Voir détails
              },
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUpcoming ? AppColors.primary_color.withOpacity(0.1) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.medical_services_outlined,
                        color: isUpcoming ? AppColors.primary_color : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor != null 
                              ? "Dr. ${doctor['nom'] ?? (doctor['user'] != null ? doctor['user']['username'] : 'Inconnu')}" 
                              : "Médecin",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doctor?['speciality'] ?? "Spécialité",
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14, color: Colors.blue),
                              const SizedBox(width: 5),
                              Text(
                                "${_formatDate(apt['appointmentDate'])} - ${_formatTime(slot?['startTime'])}",
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isUpcoming && status == 'PENDING')
                      IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                        tooltip: "Annuler",
                        onPressed: () => _showCancelDialog(aptId),
                      )
                    else if (status == 'ACTIVATED')
                      ElevatedButton(
                        onPressed: () => _enterChat(apt),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        child: const Text("Chat"),
                      )
                    else
                      _buildStatusBadge(status),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _enterChat(Map<String, dynamic> apt) {
    final doctor = apt['doctor'];
    final doctorName = doctor != null 
        ? (doctor['nom'] ?? (doctor['user'] != null ? doctor['user']['username'] : 'Médecin'))
        : 'Médecin';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDoctorChatScreen(
          conversationId: apt['id'].toString(),
          senderId: apt['patient']?['id']?.toString() ?? "",
          receiverName: "Dr. $doctorName",
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'CANCELLED':
        color = Colors.red;
        label = "Annulé";
        break;
      case 'EXPIRED':
        color = Colors.orange;
        label = "Expiré";
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showCancelDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Annuler le rendez-vous ?"),
        content: const Text("Voulez-vous vraiment annuler ce rendez-vous ? Cette action est irréversible."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Non")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await _appointmentService.cancelAppointment(id);
              if (!mounted) return; // Sécurité : vérifie si l'écran est toujours affiché
              
              if (success) {
                _loadAppointments();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ Rendez-vous annulé"), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text("Oui, annuler", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
