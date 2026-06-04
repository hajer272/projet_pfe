import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/views/chat/patient_doctor_chat_screen.dart';
import 'package:projet_pfe/core/utils/pdf_generator.dart';
import 'package:projet_pfe/widgets/dialogs/review_dialog.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/auth_provider.dart';
import 'package:projet_pfe/providers/paiement_provider.dart';
import 'package:projet_pfe/providers/rdv_provider.dart';
import 'package:projet_pfe/providers/chat_provider.dart';
import 'package:projet_pfe/providers/dossier_medical_provider.dart';

class RendezVousView extends StatefulWidget {
  final String? token;
  final double? montant;
  const RendezVousView({
    this.token,
    this.montant,
    super.key});

  @override
  State<RendezVousView> createState() => _RendezVousViewState();
}

class _RendezVousViewState extends State<RendezVousView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  double get montant => widget.montant ?? 70;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAppointments();
  }

  void _loadAppointments() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RdvProvider>().fetchUserAppointments();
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
      body: Consumer<RdvProvider>(
        builder: (context, rdvProvider, child) {
          if (rdvProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (rdvProvider.errorMessage != null && rdvProvider.appointments.isEmpty) {
            return Center(child: Text("Erreur: ${rdvProvider.errorMessage}"));
          }

          final allAppointments = rdvProvider.appointments;
          final upcoming = allAppointments.where((a) {
            final status = a['statut_rendez_vous'] ?? a['appointmentStatus'];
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
          // ignore: unused_local_variable
          final _ = apt['docteur'] ?? apt['docteur_demande'] ?? apt['docteur_assigne'] ?? apt['doctor'];
          final slot = apt['time_slot'];
          final status = apt['statut_rendez_vous'] ?? apt['appointmentStatus'] ?? 'PENDING';
          final paymentStatus = apt['statut_paiement'] ?? apt['paymentStatus'] ?? 'unpaid';
          final aptId = apt['id'].toString();
          final String resolvedDoctorName = apt['doctorName'] ?? "Médecin";
          final String resolvedSpecialty = apt['specialite'] ?? "Médecine Générale";
          final bool isPaid = paymentStatus.toString().toLowerCase() == 'paid';

          bool isExpired = false;
          if (apt['createdAt'] != null) {
            final created = DateTime.parse(apt['createdAt']).toLocal();
            isExpired = DateTime.now().isAfter(created.add(const Duration(hours: 1)));
          }

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {},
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
                            resolvedDoctorName.startsWith("Dr.") ? resolvedDoctorName : "Dr. $resolvedDoctorName",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            resolvedSpecialty,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14, color: Colors.blue),
                              const SizedBox(width: 5),
                              Text(
                                "${_formatDate(apt['statut_rendez_vous'] != null ? apt['date_rendez_vous'] : apt['appointmentDate'])} - ${_formatTime(slot?['startTime'])}",
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (status == 'ACTIVATED')
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _enterChat(apt),
                            icon: const Icon(Icons.chat, size: 16),
                            label: const Text("Chatter"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                          const SizedBox(height: 5),
                          OutlinedButton.icon(
                            onPressed: () => _showMedicalRecord(apt),
                            icon: const Icon(Icons.description, size: 16),
                            label: const Text("Dossier"),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                        ],
                      )
                    else if (status == 'PENDING')
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RendezVousTimer(
                            createdAt: apt['createdAt'],
                            onExpired: () => _loadAppointments(),
                          ),
                          if (!isExpired) ...[
                            const SizedBox(height: 5),
                            TextButton.icon(
                              onPressed: () => _cancelAppointment(aptId),
                              icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 16),
                              label: const Text("Annuler", style: TextStyle(color: Colors.red, fontSize: 12)),
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                            ),
                          ],
                        ],
                      )
                    else if (status == 'CONFIRMED')
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isPaid)
                            ElevatedButton.icon(
                              onPressed: () => _handlePayment(apt),
                              icon: const Icon(Icons.payment, size: 16),
                              label: const Text("Payer"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 15),
                              ),
                            )
                          else
                            _buildStatusBadge('PAYÉ'),
                        ],
                      )
                    else if (status == 'COMPLETED')
                      Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _showMedicalRecord(apt),
                            icon: const Icon(Icons.download, size: 16),
                            label: const Text("Dossier"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                          const SizedBox(height: 5),
                          TextButton.icon(
                            onPressed: () => _leaveReview(apt),
                            icon: const Icon(Icons.star_outline, size: 16, color: Colors.amber),
                            label: const Text("Avis", style: TextStyle(color: Colors.amber, fontSize: 12)),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          ),
                        ],
                      )
                    else
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildStatusBadge(status),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showMedicalRecord(Map<String, dynamic> apt) async {
    final patient = apt['patient'];
    if (patient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Données patient introuvables pour ce rendez-vous."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🔄 Préparation du dossier complet...")),
    );
    try {
      final recordProvider = context.read<DossierMedicalProvider>();
      await recordProvider.fetchMyRecord();
      final record = recordProvider.currentRecord;
      final allApts = context.read<RdvProvider>().appointments;

      // Enrichir le patient avec les données disponibles dans l'appointment
      final enrichedPatient = {
        'nom': patient['nom'] ?? apt['doctorName'] ?? 'Patient',
        'telephone': patient['telephone'] ?? '',
        'adresse': patient['adresse'] ?? '',
        ...Map<String, dynamic>.from(patient),
      };

      final savedPath = await PdfGenerator.generateFullMedicalRecordPdf(
        patient: enrichedPatient,
        record: record ?? {},
        appointments: allApts,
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
            content: Text("Erreur dossier : $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _cancelAppointment(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Annuler le rendez-vous"),
        content: const Text("Voulez-vous vraiment annuler ce rendez-vous ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Non")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Oui, annuler", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;
    final rdvProvider = context.read<RdvProvider>();
    final success = await rdvProvider.cancelAppointment(id);
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rendez-vous annulé avec succès"), backgroundColor: Colors.green));
      } else {
        final errorMsg = rdvProvider.errorMessage ?? "Erreur lors de l'annulation";
        final cleanMsg = errorMsg.startsWith("Exception: ") ? errorMsg.substring("Exception: ".length) : errorMsg;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(cleanMsg), backgroundColor: Colors.red, duration: const Duration(seconds: 5)));
      }
    }
  }

  void _enterChat(Map<String, dynamic> apt) async {
    final doctor = apt['docteur'] ?? apt['docteur_demande'] ?? apt['docteur_assigne'] ?? apt['doctor'];
    final patient = apt['patient'];
    final String doctorName = apt['doctorName'] ?? "Médecin";
    final doctorId = doctor?['id']?.toString() ?? "";
    final patientId = patient?['id']?.toString() ?? "";
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.createOrGetConversation(
      appointmentId: apt['id'].toString(),
      patientId: patientId,
      doctorId: doctorId,
      patientName: patient?['nom'] ?? "Patient",
      doctorName: "Dr. $doctorName",
    );
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDoctorChatScreen(
          conversationId: apt['id'].toString(),
          senderId: "P_$patientId",
          receiverName: "Dr. $doctorName",
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'CANCELLED': color = Colors.red; label = "Annulé"; break;
      case 'EXPIRED': color = Colors.orange; label = "Expiré"; break;
      default: color = Colors.grey; label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  void _leaveReview(Map<String, dynamic> apt) async {
    final doctor = apt['docteur'] ?? apt['docteur_demande'] ?? apt['docteur_assigne'] ?? apt['doctor'];
    final patient = apt['patient'];
    if (doctor == null || patient == null) return;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ReviewDialog(
        doctorId: doctor['id'],
        patientId: patient['id'],
        appointmentId: apt['id'],
        doctorName: doctor['nom'] ?? "Médecin",
      ),
    );
    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Merci pour votre avis !"), backgroundColor: Colors.green));
    }
  }

  Future<void> _handlePayment(Map<String, dynamic> apt) async {
    final paymentProvider = context.read<PaiementProvider>();
    if (paymentProvider.isLoading) return;

    final rdvProvider = context.read<RdvProvider>();
    final authProvider = context.read<AuthProvider>();
    final token = authProvider.token;
    if (token == null) return;
    final aptId = apt['id'];
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Initialisation du paiement...")));
    paymentProvider.initPaiment(rendezVousId: aptId, amount: montant, currency: 'eur');
    final paid = await paymentProvider.processPayment(token: token);
    if (mounted) {
      if (paid) {
        await rdvProvider.updateStatusToPaid(aptId.toString(), token);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("paiement effectué avec succée !"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ));
        }
        _loadAppointments();
      } else {
        if (!paymentProvider.isPaimentCancelled) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(paymentProvider.errorMessage ?? "Erreur de paiement"), backgroundColor: Colors.red));
        }
      }
    }
  }
}

class RendezVousTimer extends StatefulWidget {
  final String? createdAt;
  final VoidCallback onExpired;
  const RendezVousTimer({super.key, this.createdAt, required this.onExpired});
  @override
  State<RendezVousTimer> createState() => _RendezVousTimerState();
}

class _RendezVousTimerState extends State<RendezVousTimer> {
  late DateTime _expireTime;
  late Stream<int> _timerStream;
  bool _isExpired = false;
  @override
  void initState() {
    super.initState();
    _calculateExpireTime();
    _timerStream = Stream.periodic(const Duration(seconds: 1), (i) => i);
  }
  void _calculateExpireTime() {
    if (widget.createdAt == null) { _expireTime = DateTime.now(); _isExpired = true; return; }
    final created = DateTime.parse(widget.createdAt!).toLocal();
    _expireTime = created.add(const Duration(hours: 1));
    _isExpired = DateTime.now().isAfter(_expireTime);
  }
  @override
  Widget build(BuildContext context) {
    if (_isExpired) return const Text("Temps de réflexion expiré", style: TextStyle(color: Colors.grey, fontSize: 10, fontStyle: FontStyle.italic));
    return StreamBuilder<int>(
      stream: _timerStream,
      builder: (context, snapshot) {
        final now = DateTime.now();
        final diff = _expireTime.difference(now);
        if (diff.isNegative) {
          WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted && !_isExpired) { setState(() => _isExpired = true); widget.onExpired(); } });
          return const Text("Expiré", style: TextStyle(color: Colors.grey, fontSize: 10));
        }
        final minutes = diff.inMinutes;
        final seconds = diff.inSeconds % 60;
        final timerStr = "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(5), border: Border.all(color: Colors.red.shade100)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, size: 12, color: Colors.red),
              const SizedBox(width: 4),
              Text(timerStr, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
            ],
          ),
        );
      },
    );
  }
}
