import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dossier_medical_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/pdf_helper.dart';
import '../../core/utils/pdf_generator.dart';

class MedicalRecordView extends StatefulWidget {
  final String? patientId; 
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
  Map<String, dynamic>? record;
  bool isLoading = true;
  bool isEditing = false;

  late TextEditingController _historyController;
  late TextEditingController _allergiesController;
  late TextEditingController _ordonnanceController;
  late TextEditingController _analysesController;
  late TextEditingController _radiosController;
  late TextEditingController _medicamentsController;

  @override
  void initState() {
    super.initState();
    _historyController = TextEditingController();
    _allergiesController = TextEditingController();
    _ordonnanceController = TextEditingController();
    _analysesController = TextEditingController();
    _radiosController = TextEditingController();
    _medicamentsController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRecord();
    });
  }

  Future<void> _loadRecord() async {
    setState(() => isLoading = true);
    
    final recordProvider = context.read<DossierMedicalProvider>();
    
    if (widget.patientId != null) {
      await recordProvider.fetchPatientRecord(widget.patientId!);
    } else {
      await recordProvider.fetchMyRecord();
    }

    final data = recordProvider.currentRecord;

    if (data != null) {
      setState(() {
        record = data;
        _historyController.text = data['historique'] ?? "";
        _allergiesController.text = data['allergies'] ?? "";
        _ordonnanceController.text = data['ordonnance'] ?? "";
        _analysesController.text = data['analyses'] ?? "";
        _radiosController.text = data['radios'] ?? "";
        _medicamentsController.text = data['medicaments'] ?? "";
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveChanges() async {
    if (record == null) return;

    setState(() => isLoading = true);
    final recordProvider = context.read<DossierMedicalProvider>();

    // IMPORTANT : L'API backend PUT /rendez-vous/dossier-patient/:id
    // attend l'ID du PATIENT (pas l'ID du dossier médical).
    // En mode médecin, widget.patientId contient l'ID du patient.
    // En mode patient, on utilise l'ID du dossier (cas non éditable actuellement).
    final idForUpdate = widget.patientId ?? record!['documentId']?.toString() ?? record!['id']?.toString();

    if (idForUpdate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur : ID patient introuvable pour la mise à jour."),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => isLoading = false);
      return;
    }

    final success = await recordProvider.updateRecord(
      idForUpdate,
      historique: _historyController.text,
      allergies: _allergiesController.text,
      ordonnance: _ordonnanceController.text,
      analyses: _analysesController.text,
      radios: _radiosController.text,
      medicaments: _medicamentsController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Dossier médical mis à jour avec succès"),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        isEditing = false;
        isLoading = false;
      });
      _loadRecord();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la mise à jour (ID: $idForUpdate)"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _historyController.dispose();
    _allergiesController.dispose();
    _ordonnanceController.dispose();
    _analysesController.dispose();
    _radiosController.dispose();
    _medicamentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: Text(widget.patientName != null ? "Dossier de ${widget.patientName}" : "Mon Dossier Médical"),
          backgroundColor: AppColors.primary_color,
          foregroundColor: Colors.white,
          actions: [
            if (widget.isDoctor && record != null)
              IconButton(
                icon: Icon(isEditing ? Icons.close : Icons.edit_note),
                onPressed: () => setState(() => isEditing = !isEditing),
              )
          ],
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Historique", icon: Icon(Icons.history)),
              Tab(text: "Ordonnance", icon: Icon(Icons.description)),
              Tab(text: "Analyses", icon: Icon(Icons.biotech)),
              Tab(text: "Radios", icon: Icon(Icons.settings_overscan)),
            ],
          ),
        ),
        body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : record == null
            ? _buildEmptyState()
            : TabBarView(
                children: [
                  _buildGeneralTab(),
                  _buildOrdonnanceTab(),
                  _buildAnalysesTab(),
                  _buildRadiosTab(),
                ],
              ),
        floatingActionButton: isEditing
          ? FloatingActionButton.extended(
              onPressed: _saveChanges,
              label: const Text("Enregistrer tout"),
              icon: const Icon(Icons.save),
              backgroundColor: Colors.green,
            )
          : null,
      ),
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

  Widget _buildGeneralTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSection(
            title: "Allergies et Contre-indications",
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            controller: _allergiesController,
            hint: "Saisir les allergies...",
            content: record!['allergies'],
          ),
          const SizedBox(height: 20),
          _buildSection(
            title: "Historique Médical Global",
            icon: Icons.history_edu,
            color: Colors.blue,
            controller: _historyController,
            hint: "Saisir l'historique médical...",
            content: record!['historique'],
            maxLines: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildOrdonnanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (!isEditing && record != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Bouton Ordonnance PDF
                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      final path = await PdfHelper.generateAndPrintPrescription(
                        patientName: widget.patientName ?? "Patient",
                        doctorName: widget.isDoctor
                            ? "Votre Medecin"
                            : (record?['docteur']?['nom'] ?? "Votre Medecin"),
                        ordonnanceContent: _ordonnanceController.text,
                        medicamentsContent: _medicamentsController.text,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              path != null
                                  ? "✅ Ordonnance téléchargée dans : $path"
                                  : "PDF ouvert dans le gestionnaire de fichiers",
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 5),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Erreur PDF ordonnance : $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.description_outlined),
                  label: const Text("Ordonnance PDF"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                // Bouton Dossier Complet PDF
                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      final path = await PdfGenerator.generateFullMedicalRecordPdf(
                        patient: {
                          'nom': widget.patientName ?? 'Patient',
                          'telephone': record?['telephone'] ?? '',
                          'adresse': record?['adresse'] ?? '',
                        },
                        record: record ?? {},
                        appointments: const [],
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              path != null
                                  ? "✅ Dossier téléchargé dans : $path"
                                  : "PDF ouvert dans le gestionnaire de fichiers",
                            ),
                            backgroundColor: Colors.indigo,
                            duration: const Duration(seconds: 5),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Erreur PDF dossier : $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.download),
                  label: const Text("Dossier PDF"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          if (!isEditing && record != null) const SizedBox(height: 15),
          _buildSection(
            title: "Medicaments Actuels",
            icon: Icons.medication,
            color: Colors.purple,
            controller: _medicamentsController,
            hint: "Liste des medicaments...",
            content: record!['medicaments'],
          ),
          const SizedBox(height: 20),
          _buildSection(
            title: "Derniere Ordonnance",
            icon: Icons.assignment,
            color: Colors.teal,
            controller: _ordonnanceController,
            hint: "Details de l'ordonnance...",
            content: record!['ordonnance'],
            maxLines: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: _buildSection(
        title: "Analyses à effectuer / Résultats",
        icon: Icons.science,
        color: Colors.redAccent,
        controller: _analysesController,
        hint: "Liste des analyses...",
        content: record!['analyses'],
        maxLines: 15,
      ),
    );
  }

  Widget _buildRadiosTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: _buildSection(
        title: "Radiographies & Imagerie",
        icon: Icons.screenshot,
        color: Colors.blueGrey,
        controller: _radiosController,
        hint: "Notes sur les radios...",
        content: record!['radios'],
        maxLines: 15,
      ),
    );
  }

  Widget _buildSection({
    required String title, 
    required IconData icon, 
    required Color color, 
    required TextEditingController controller,
    required String hint,
    String? content,
    int maxLines = 4,
  }) {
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
          isEditing
            ? TextField(
                controller: controller,
                maxLines: maxLines,
                decoration: InputDecoration(
                  hintText: hint,
                  border: const OutlineInputBorder(),
                  fillColor: Colors.grey.shade50,
                  filled: true,
                ),
              )
            : Text(
                (content == null || content.isEmpty) ? "Aucune donnée renseignée" : content,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
        ],
      ),
    );
  }
}
