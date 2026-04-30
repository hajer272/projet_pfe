import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/medical_record/medical_record_service.dart';
import '../../core/constants/app_colors.dart';

class MedicalRecordView extends StatefulWidget {
  final String? patientId; // Si null, on charge le dossier de l'utilisateur connecté
  final String? patientName;
  final bool isDoctor;

  const MedicalRecordView({
    super.key, 
    this.patientId, 
    this.patientName,
    this.isDoctor = false,
  });

  @override
  State<MedicalRecordView> createState() => _MedicalRecordViewState();
}

class _MedicalRecordViewState extends State<MedicalRecordView> {
  final MedicalRecordService _recordService = MedicalRecordService();
  
  Map<String, dynamic>? record;
  bool isLoading = true;
  bool isEditing = false;

  late TextEditingController _historyController;
  late TextEditingController _allergiesController;

  @override
  void initState() {
    super.initState();
    _historyController = TextEditingController();
    _allergiesController = TextEditingController();
    _loadRecord();
  }

  Future<void> _loadRecord() async {
    setState(() => isLoading = true);
    
    Map<String, dynamic>? data;
    if (widget.patientId != null) {
      data = await _recordService.getPatientRecord(widget.patientId!);
    } else {
      data = await _recordService.getMyRecord();
    }

    if (data != null) {
      setState(() {
        record = data;
        _historyController.text = data!['historique'] ?? "";
        _allergiesController.text = data!['allergies'] ?? "";
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveChanges() async {
    if (record == null) return;
    
    setState(() => isLoading = true);
    final success = await _recordService.updateRecord(
      record!['id'],
      historique: _historyController.text,
      allergies: _allergiesController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Dossier médical mis à jour"), backgroundColor: Colors.green),
      );
      setState(() {
        isEditing = false;
        isLoading = false;
      });
      _loadRecord();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Erreur lors de la mise à jour"), backgroundColor: Colors.red),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _historyController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(widget.patientName != null ? "Dossier de ${widget.patientName}" : "Mon Dossier Médical"),
        backgroundColor: AppColors.primary_color,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isDoctor && record != null)
            IconButton(
              icon: Icon(isEditing ? Icons.close : Icons.edit),
              onPressed: () => setState(() => isEditing = !isEditing),
            )
        ],
      ),
      body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : record == null
          ? _buildEmptyState()
          : _buildContent(),
      floatingActionButton: isEditing
        ? FloatingActionButton.extended(
            onPressed: _saveChanges,
            label: const Text("Enregistrer"),
            icon: const Icon(Icons.save),
            backgroundColor: Colors.green,
          )
        : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_off_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 15),
          const Text("Aucun dossier médical trouvé", style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            title: "Allergies et Contre-indications",
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            child: isEditing
              ? TextField(
                  controller: _allergiesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "Saisir les allergies...",
                    border: OutlineInputBorder(),
                  ),
                )
              : Text(
                  record!['allergies'] ?? "Aucune allergie renseignée",
                  style: const TextStyle(fontSize: 16),
                ),
          ),
          const SizedBox(height: 25),
          _buildSection(
            title: "Historique Médical & Notes",
            icon: Icons.history_edu,
            color: AppColors.primary_color,
            child: isEditing
              ? TextField(
                  controller: _historyController,
                  maxLines: 10,
                  decoration: const InputDecoration(
                    hintText: "Saisir l'historique médical...",
                    border: OutlineInputBorder(),
                  ),
                )
              : Text(
                  record!['historique'] ?? "Aucun historique disponible",
                  style: const TextStyle(fontSize: 16),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Color color, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const Divider(height: 25),
          child,
        ],
      ),
    );
  }
}
