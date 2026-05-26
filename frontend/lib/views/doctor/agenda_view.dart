import 'package:flutter/material.dart';
import '../../services/docteur/agenda_service.dart';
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
    {'key': 'normal',  'label': 'Normal', 'color': AppColors.primary_color},
    {'key': 'OnCall',  'label': 'Urgence','color': Color(0xFFE67E22)}, // Orange pour urgence
    {'key': 'Off',     'label': 'Congé','color': Color(0xFF95A5A6)}, // Gris pour congé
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
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  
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
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50, height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Planifier : ${frenchDays[englishDays.indexOf(dayData['dayOfWeek'] ?? 'Monday')]}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary_color),
              ),
              if (dayData['date'] != null)
                Text(_formatDate(dayData['date']), style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
              const SizedBox(height: 25),
              const Text('Type de journée', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? color : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: 2),
                          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)] : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          Text(
                            type['label'] as String,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey.shade700,
                              fontWeight: FontWeight.bold, fontSize: 13,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 25),
              const Text('Notes ou consignes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Ex: Disponible uniquement le matin...',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: AppColors.primary_color, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 30),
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
                      _snack('Planning mis à jour avec succès', AppColors.primary_color);
                    } else {
                      _snack('Échec de la mise à jour', Colors.red);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary_color,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                  ),
                  child: const Text('Enregistrer les modifications', 
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTimeDialog(int dayPlanId, List<dynamic> existingSlots) async {
    TimeOfDay start = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay end   = const TimeOfDay(hour: 8, minute: 30);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Ajouter un créneau', style: TextStyle(color: AppColors.primary_color, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTimeSelector(
                label: "Heure de début",
                time: start,
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: start);
                  if (t != null) setDialog(() => start = t);
                },
              ),
              const SizedBox(height: 15),
              _buildTimeSelector(
                label: "Heure de fin",
                time: end,
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: end);
                  if (t != null) setDialog(() => end = t);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Annuler', style: TextStyle(color: Colors.grey.shade600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary_color,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final startStr = '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
                final endStr   = '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
                
                final startMin = _toMinutes(startStr);
                final endMin   = _toMinutes(endStr);

                if (startMin >= endMin) {
                  _snack('L\'heure de début doit être avant l\'heure de fin', Colors.red);
                  return;
                }

                final overlap = existingSlots.any((s) {
                  final es = _toMinutes((s['startTime'] as String? ?? '00:00').substring(0, 5));
                  final ee = _toMinutes((s['endTime']   as String? ?? '00:00').substring(0, 5));
                  return startMin < ee && endMin > es;
                });

                if (overlap) {
                  _snack('Ce créneau chevauche un horaire existant', Colors.orange);
                  return;
                }

                final ok = await _agendaService.addTimeSlot(dayPlanId, startStr, endStr);
                if (!mounted) return;
                if (ok) {
                  Navigator.pop(ctx);
                  _loadAgenda();
                } else {
                  _snack('Erreur lors de l\'ajout', Colors.red);
                }
              },
              child: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector({required String label, required TimeOfDay time, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
            Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary_color),
            ),
          ],
        ),
      ),
    );
  }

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
          IconButton(
            icon: const Icon(Icons.auto_fix_high), 
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Réinitialiser l\'agenda ?'),
                  content: const Text('Cela va créer un nouveau planning pour cette semaine.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmer')),
                  ],
                ),
              );
              if (confirm == true) {
                setState(() => isLoading = true);
                await _agendaService.initializeAgenda(widget.doctorId);
                _loadAgenda();
              }
            },
            tooltip: 'Réinitialiser l\'agenda',
          ),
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
