import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/services/doctor/agenda_service.dart';
import 'package:projet_pfe/services/appointment/appointment_service.dart';
import 'package:projet_pfe/core/service/api_service.dart';

class DoctorBookingView extends StatefulWidget {
  final Map<String, dynamic> doctor;
  
  const DoctorBookingView({super.key, required this.doctor});

  @override
  State<DoctorBookingView> createState() => _DoctorBookingViewState();
}

class _DoctorBookingViewState extends State<DoctorBookingView> {
  final AgendaService _agendaService = AgendaService();
  final AppointmentService _appointmentService = AppointmentService();
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? agenda;
  bool isLoading = true;
  String? patientId;

  String? selectedDay;
  Map<String, dynamic>? selectedSlot;
  bool isBooking = false;

  static const List<String> _englishDays = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
  static const List<String> _frenchDays = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"];
  static const List<String> _frenchMonths = ["", "Janvier", "Février", "Mars", "Avril", "Mai", "Juin", "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre"];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.get('userId')?.toString();
      
      if (userId != null) {
        final patientRes = await _apiService.get('/patients/me');
        final patientData = patientRes.data['data'] as List?;
        if (patientData != null && patientData.isNotEmpty) {
          patientId = patientData.first['documentId'] ?? patientData.first['id'].toString();
        }
      }

      final doctorId = widget.doctor['documentId'] ?? widget.doctor['id'].toString();
      final data = await _agendaService.getDoctorAgendaForPatient(doctorId);
      
      if (mounted) {
        setState(() {
          agenda = data;
          selectedDay = _englishDays.first; // Lundi par défaut
          isLoading = false;
        });
      }
    } catch (e) {
      print("ERROR: _loadData failed: $e");
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors du chargement des données : $e")),
        );
      }
    }
  }

  String formatTime(String? fullTime) {
    if (fullTime == null || fullTime.length < 5) return "--:--";
    return fullTime.substring(0, 5);
  }

  String _formatFullDate() {
    try {
      if (selectedDay == null || agenda == null || agenda?['weekStartDate'] == null) return "";
      
      final index = _englishDays.indexOf(selectedDay!);
      if (index == -1) return "";

      final startDateStr = agenda!['weekStartDate'].toString();
      final startDate = DateTime.tryParse(startDateStr);
      if (startDate == null) return "";

      final date = startDate.add(Duration(days: index));
      
      final dayFr = _frenchDays[index];
      final monthFr = (date.month >= 1 && date.month <= 12) ? _frenchMonths[date.month] : "";
      
      return "$dayFr ${date.day} $monthFr ${date.year}";
    } catch (e) {
      print("Error in _formatFullDate: $e");
      return "";
    }
  }

  Future<void> _confirmBooking() async {
    if (selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez sélectionner un créneau horaire.")),
      );
      return;
    }

    setState(() => isBooking = true);

    try {
      // On utilise profileId car c'est l'ID du Profil Docteur dans Strapi, et non l'ID Utilisateur
      final doctorProfileId = widget.doctor['profileId']?.toString() ?? widget.doctor['documentId'] ?? widget.doctor['id'].toString();
      final dateStr = agenda?['weekStartDate'] ?? DateTime.now().toIso8601String();
      final date = DateTime.parse(dateStr);

      print("DEBUG: Tentative de réservation - Patient: $patientId, Doctor: $doctorProfileId, Slot: ${selectedSlot!['id']}");

      final success = await _appointmentService.bookAppointment(
        doctorId: doctorProfileId,
        timeSlotId: selectedSlot!['id'].toString(),
        date: date,
      );

      setState(() => isBooking = false);

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Demande de rendez-vous envoyée avec succès !"),
            backgroundColor: Colors.green,
          ),
        );
        _loadData(); // Recharger pour rafraîchir les créneaux
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Erreur lors de la réservation. Vérifiez vos permissions."), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("DEBUG: Erreur critique lors de la confirmation: $e");
      setState(() => isBooking = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Une erreur est survenue : $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docName = widget.doctor['nom'] ?? "Médecin";
    final docSpec = widget.doctor['speciality'] ?? "Spécialité";

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary_color))
          : CustomScrollView(
              slivers: [
                // 1. App Bar & Profile Header
                SliverAppBar(
                  expandedHeight: 180,
                  pinned: true,
                  backgroundColor: AppColors.primary_color,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primary_color, Color(0xFF6A85B6)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 80, left: 20, right: 20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const CircleAvatar(
                                radius: 35,
                                backgroundColor: Colors.white,
                                child: Icon(Icons.person, size: 45, color: AppColors.primary_color),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Dr. $docName",
                                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    docSpec,
                                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Sélection du Jour
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.only(top: 20, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            "Sélectionnez un jour",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            itemCount: _englishDays.length,
                            itemBuilder: (context, index) {
                              final dayEng = _englishDays[index];
                              final dayFr = _frenchDays[index];
                              final isSelected = selectedDay == dayEng;
                              
                              // Calcul de la date relative
                              DateTime? dayDate;
                              if (agenda?['weekStartDate'] != null) {
                                dayDate = DateTime.parse(agenda!['weekStartDate']).add(Duration(days: index));
                              }

                              return GestureDetector(
                                onTap: () => setState(() {
                                  selectedDay = dayEng;
                                  selectedSlot = null;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: 70,
                                  margin: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary_color : Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: isSelected 
                                      ? [BoxShadow(color: AppColors.primary_color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                                      : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        dayFr.substring(0, 3),
                                        style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 12),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        dayDate?.day.toString() ?? "-",
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.black87, 
                                          fontSize: 20, 
                                          fontWeight: FontWeight.bold
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 3. Grille des Heures
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: _buildTimeSlotsSliver(),
                ),

                // Espace pour le bouton flottant du bas
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
      bottomSheet: _buildBottomConfirmPanel(),
    );
  }

  Widget _buildTimeSlotsSliver() {
    if (agenda == null) {
      return const SliverToBoxAdapter(child: Center(child: Text("Agenda non disponible")));
    }

    final dayPlans = agenda!['dayplans'] as List? ?? [];
    final currentDayPlan = dayPlans.firstWhere(
      (d) => d['dayOfWeek'] == selectedDay,
      orElse: () => null,
    );

    if (currentDayPlan == null) {
      return const SliverToBoxAdapter(
        child: Center(child: Text("Aucune disponibilité ce jour-là.", style: TextStyle(color: Colors.grey))),
      );
    }

    final slots = currentDayPlan['time_slots'] as List? ?? [];
    if (slots.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Text("Aucun créneau horaire défini.", style: TextStyle(color: Colors.grey))),
      );
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final slot = slots[index];
          final isSelected = selectedSlot != null && selectedSlot!['id'] == slot['id'];

          return GestureDetector(
            onTap: () => setState(() => selectedSlot = slot),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary_color : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary_color : Colors.grey.shade200,
                  width: 1.5
                ),
                boxShadow: isSelected 
                  ? [BoxShadow(color: AppColors.primary_color.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]
                  : null,
              ),
              child: Center(
                child: Text(
                  formatTime(slot['startTime']),
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.primary_color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          );
        },
        childCount: slots.length,
      ),
    );
  }

  Widget _buildBottomConfirmPanel() {
    if (isLoading) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedSlot != null) 
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primary_color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.event_available, color: AppColors.primary_color),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Créneau sélectionné", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(
                        _formatFullDate(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        "à ${formatTime(selectedSlot!['startTime'])}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary_color),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: selectedSlot == null || isBooking ? null : _confirmBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary_color,
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: isBooking
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      "Prendre RDV",
                      style: TextStyle(
                        fontSize: 18, 
                        color: selectedSlot == null ? Colors.white.withOpacity(0.5) : Colors.white, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
