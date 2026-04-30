import 'package:flutter/material.dart';
import '../../services/doctor/agenda_service.dart';
import '../../core/constants/app_colors.dart';

class DoctorAgendaView extends StatefulWidget {
  final String doctorId;
  const DoctorAgendaView({super.key, required this.doctorId});

  @override
  State<DoctorAgendaView> createState() => _DoctorAgendaViewState();
}

class _DoctorAgendaViewState extends State<DoctorAgendaView> {
  final AgendaService _agendaService = AgendaService();

  final List<String> englishDays = ["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"];
  final List<String> frenchDays  = ["Lundi","Mardi","Mercredi","Jeudi","Vendredi","Samedi","Dimanche"];

  bool isLoading = true;
  Map<String, dynamic>? agenda;

  static const _dayTypes = [
    {'key': 'normal',  'label': 'Normal',  'icon': Icons.check_circle_outline, 'color': Color(0xFF2563EB)},
    {'key': 'OnCall',  'label': 'Urgence', 'icon': Icons.emergency,             'color': Color(0xFFDC2626)},
    {'key': 'Off',     'label': 'Congé',   'icon': Icons.beach_access,          'color': Color(0xFF6B7280)},
  ];

  // Convert "HH:mm" to total minutes for numeric comparison
  int _toMinutes(String t) {
    final parts = t.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  @override
  void initState() {
    super.initState();
    _loadAgenda();
  }

  void _loadAgenda() async {
    setState(() => isLoading = true);
    final data = await _agendaService.getWeekAgenda(widget.doctorId);
    setState(() {
      agenda = data;
      isLoading = false;
    });
  }

  String _formatTime(String? t) {
    if (t == null || t.length < 5) return '--:--';
    return t.substring(0, 5);
  }

  String _formatDate(String? d) {
    if (d == null) return '';
    final parts = d.split('-');
    return parts.length == 3 ? '${parts[2]}/${parts[1]}' : d;
  }

  Map<String, dynamic> _getDayTypeConfig(String? key) {
    return _dayTypes.firstWhere((t) => t['key'] == key, orElse: () => _dayTypes[0]);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  // ─── Day type selector bottom sheet ───────────────────────────────────────
  void _showDayTypeSheet(Map<String, dynamic> dayData) {
    final notesCtrl = TextEditingController(text: dayData['notes'] ?? '');
    String selected = dayData['dayType'] ?? 'normal';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                frenchDays[englishDays.indexOf(dayData['dayOfWeek'] ?? 'Monday')],
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              if (dayData['date'] != null)
                Text(_formatDate(dayData['date']), style: TextStyle(color: Colors.grey.shade500)),
              const SizedBox(height: 20),
              const Text('Type de journée', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 12),
              Row(
                children: _dayTypes.map((type) {
                  final isSelected = selected == type['key'];
                  final color = type['color'] as Color;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setSheet(() => selected = type['key'] as String),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? color : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
                        ),
                        child: Column(children: [
                          Icon(type['icon'] as IconData, color: isSelected ? Colors.white : Colors.grey, size: 22),
                          const SizedBox(height: 4),
                          Text(
                            type['label'] as String,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.w600, fontSize: 12,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Notes (optionnel)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Ex: Remplacement, garde de nuit...',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final ok = await _agendaService.updateDayType(
                      dayData['id'] as int,
                      selected,
                      notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                    );
                    if (!mounted) return;
                    if (ok) {
                      Navigator.pop(ctx);
                      _loadAgenda();
                      _snack('✅ Type de journée mis à jour', Colors.green);
                    } else {
                      _snack('❌ Échec de la mise à jour', Colors.red);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary_color,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Enregistrer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Add time slot dialog ──────────────────────────────────────────────────
  void _showAddTimeDialog(int dayPlanId, List<dynamic> existingSlots) {
    final startCtrl = TextEditingController(text: "08:00");
    final endCtrl   = TextEditingController(text: "08:30");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.access_time, color: AppColors.primary_color),
          SizedBox(width: 8),
          Text('Nouveau créneau'),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: startCtrl,
            keyboardType: TextInputType.datetime,
            decoration: InputDecoration(
              labelText: 'Début (HH:mm)',
              prefixIcon: const Icon(Icons.schedule),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: endCtrl,
            keyboardType: TextInputType.datetime,
            decoration: InputDecoration(
              labelText: 'Fin (HH:mm)',
              prefixIcon: const Icon(Icons.schedule_send),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary_color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final newStart = startCtrl.text.trim();
              final newEnd   = endCtrl.text.trim();
              final rx = RegExp(r'^\d{2}:\d{2}$');

              if (!rx.hasMatch(newStart) || !rx.hasMatch(newEnd)) {
                _snack('❌ Format invalide. Utilisez HH:mm', Colors.red);
                return;
              }

              final startMin = _toMinutes(newStart);
              final endMin   = _toMinutes(newEnd);

              if (startMin >= endMin) {
                _snack('❌ L\'heure de début doit être avant la fin', Colors.red);
                return;
              }

              final overlap = existingSlots.any((s) {
                final es = _toMinutes((s['startTime'] as String? ?? '00:00').substring(0, 5));
                final ee = _toMinutes((s['endTime']   as String? ?? '00:00').substring(0, 5));
                return startMin < ee && endMin > es;
              });

              if (overlap) {
                _snack('❌ Ce créneau chevauche un créneau existant', Colors.orange);
                return;
              }

              final ok = await _agendaService.addTimeSlot(dayPlanId, newStart, newEnd);
              if (!mounted) return;
              if (ok) {
                Navigator.pop(ctx);
                _loadAgenda();
              } else {
                _snack('❌ Erreur lors de l\'ajout', Colors.red);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Mon Agenda', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary_color,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAgenda),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : agenda == null
              ? _buildEmptyState()
              : _buildAgendaList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary_color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.calendar_month, size: 60, color: AppColors.primary_color),
          ),
          const SizedBox(height: 24),
          const Text('Aucun agenda détecté', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Initialisez votre planning pour cette semaine',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
              setState(() => isLoading = true);
              final ok = await _agendaService.initializeAgenda(widget.doctorId);
              if (!mounted) return;
              if (ok) _loadAgenda();
              else setState(() => isLoading = false);
            },
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Initialiser mon Agenda'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary_color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildAgendaList() {
    final dayPlans = agenda?['dayplans'] as List? ?? [];
    return Column(
      children: [
        // Legend
        Container(
          color: AppColors.primary_color,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _dayTypes.map((t) => Row(children: [
              Icon(t['icon'] as IconData, color: Colors.white70, size: 14),
              const SizedBox(width: 4),
              Text(t['label'] as String, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])).toList(),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: frenchDays.length,
            itemBuilder: (context, index) {
              final dayNameEng = englishDays[index];
              final dayNameFr  = frenchDays[index];
              final dayData = dayPlans.firstWhere(
                (d) => d['dayOfWeek'] == dayNameEng,
                orElse: () => null,
              );
              return _buildDayCard(dayNameFr, dayData);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDayCard(String dayFr, Map<String, dynamic>? dayData) {
    final typeKey    = dayData?['dayType'] ?? 'normal';
    final typeConfig = _getDayTypeConfig(typeKey);
    final color      = typeConfig['color'] as Color;
    final slots      = (dayData?['time_slots'] as List? ?? []);
    final isOff      = typeKey == 'Off';
    final isOnCall   = typeKey == 'OnCall';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(dayFr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                      if (dayData?['date'] != null)
                        Text(_formatDate(dayData!['date']), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ]),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(typeConfig['icon'] as IconData, color: Colors.white, size: 12),
                        const SizedBox(width: 4),
                        Text(typeConfig['label'] as String,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                ),
                if (dayData != null)
                  IconButton(
                    icon: Icon(Icons.more_vert, color: color),
                    onPressed: () => _showDayTypeSheet(dayData),
                    tooltip: 'Changer le type',
                  ),
              ],
            ),
          ),

          // Notes
          if (dayData?['notes'] != null && (dayData!['notes'] as String).isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                Icon(Icons.sticky_note_2_outlined, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(dayData['notes'],
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                ),
              ]),
            ),

          // Slots area
          Padding(
            padding: const EdgeInsets.all(16),
            child: isOff
                ? _buildOffBanner()
                : isOnCall
                    ? _buildOnCallBanner(slots, dayData)
                    : _buildNormalSlots(slots, dayData),
          ),
        ],
      ),
    );
  }

  Widget _buildOffBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.beach_access, color: Colors.grey.shade400),
        const SizedBox(width: 8),
        Text('Jour de congé', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _buildOnCallBanner(List slots, Map<String, dynamic>? dayData) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(children: [
          const Icon(Icons.emergency, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Text('Journée d\'urgence / Garde',
              style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600, fontSize: 13)),
        ]),
      ),
      if (slots.isNotEmpty) ...[
        const SizedBox(height: 10),
        _buildSlotsWrap(slots),
      ],
      if (dayData != null) ...[
        const SizedBox(height: 8),
        _buildAddSlotButton(dayData, slots),
      ],
    ]);
  }

  Widget _buildNormalSlots(List slots, Map<String, dynamic>? dayData) {
    if (dayData == null) {
      return Text('Jour indisponible', style: TextStyle(color: Colors.grey.shade400));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (slots.isEmpty)
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Aucun créneau défini',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
          ),
        )
      else
        _buildSlotsWrap(slots),
      const SizedBox(height: 8),
      _buildAddSlotButton(dayData, slots),
    ]);
  }

  Widget _buildSlotsWrap(List slots) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map<Widget>((slot) {
        final isActive = slot['isActive'] ?? true;
        return Chip(
          backgroundColor: isActive ? AppColors.primary_color.withOpacity(0.1) : Colors.red.shade50,
          side: BorderSide(color: isActive ? AppColors.primary_color.withOpacity(0.3) : Colors.red.shade200),
          avatar: Icon(Icons.schedule, size: 14, color: isActive ? AppColors.primary_color : Colors.red.shade400),
          label: Text(
            '${_formatTime(slot['startTime'])} – ${_formatTime(slot['endTime'])}',
            style: TextStyle(
              fontSize: 13,
              color: isActive ? AppColors.primary_color : Colors.red.shade700,
              decoration: isActive ? null : TextDecoration.lineThrough,
              fontWeight: FontWeight.w600,
            ),
          ),
          deleteIcon: isActive ? const Icon(Icons.close, size: 14, color: Colors.red) : null,
          onDeleted: isActive ? () async {
            if (await _agendaService.deleteTimeSlot(slot['id'])) {
              if (!mounted) return;
              _loadAgenda();
            }
          } : null,
        );
      }).toList(),
    );
  }

  Widget _buildAddSlotButton(Map<String, dynamic> dayData, List slots) {
    return OutlinedButton.icon(
      onPressed: () => _showAddTimeDialog(dayData['id'] as int, slots),
      icon: const Icon(Icons.add, size: 16),
      label: const Text('Ajouter un créneau'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary_color,
        side: BorderSide(color: AppColors.primary_color.withOpacity(0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        textStyle: const TextStyle(fontSize: 13),
      ),
    );
  }
}
