import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class CasesScreen extends StatefulWidget {
  final List<ClinicalCase> cases;
  final List<PatientRecord> patients;
  final List<DirectoryEntry> practitioners;
  final String defaultCity;
  final VoidCallback onBack;
  final void Function(ClinicalCase) onOpenCase;
  final Future<bool> Function({
    required String patientName,
    required String symptoms,
    required String duration,
    required CasePriority priority,
    required String clinicLocation,
    required String assignedDoctorId,
    required String assignedDoctorName,
    int? systolicBp,
    int? diastolicBp,
    int? heartRate,
    double? temperatureC,
    int? spo2,
  }) onAddCase;
  final Future<bool> Function({
    required String fullName,
    required int age,
    required String gender,
    required String village,
    required String phone,
    required String bloodGroup,
    required String history,
    required String allergies,
    required bool consent,
  }) onAddPatient;

  const CasesScreen({
    super.key,
    required this.cases,
    required this.patients,
    required this.practitioners,
    required this.defaultCity,
    required this.onBack,
    required this.onOpenCase,
    required this.onAddCase,
    required this.onAddPatient,
  });

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  int _tab = 0;

  void _showNewCaseSheet() {
    final nameCtrl = TextEditingController();
    final symCtrl = TextEditingController();
    final durCtrl = TextEditingController();
    final locCtrl = TextEditingController(text: widget.defaultCity);
    final bpSysCtrl = TextEditingController();
    final bpDiaCtrl = TextEditingController();
    final hrCtrl = TextEditingController();
    final tempCtrl = TextEditingController();
    final spo2Ctrl = TextEditingController();
    var priority = CasePriority.medium;
    DirectoryEntry? assigned =
        widget.practitioners.isNotEmpty ? widget.practitioners.first : null;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Log Clinical Case & Vitals',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  onChanged: (_) => setSheetState(() {}),
                  decoration: const InputDecoration(labelText: 'Patient Full Name *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: symCtrl,
                  onChanged: (_) => setSheetState(() {}),
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Symptoms & Presenting Complaint *',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: durCtrl,
                        decoration: const InputDecoration(labelText: 'Duration'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: locCtrl,
                        decoration: const InputDecoration(labelText: 'Location'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Priority', style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: CasePriority.values
                      .map((p) => FilterChip(
                            selected: priority == p,
                            onSelected: (_) => setSheetState(() => priority = p),
                            label: Text(p.label),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                Text('Vitals (optional)',
                    style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bpSysCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Sys BP'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: bpDiaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Dia BP'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: hrCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'HR bpm'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tempCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Temp °C'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: spo2Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'SpO₂ %'),
                      ),
                    ),
                  ],
                ),
                if (widget.practitioners.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Assign Practitioner',
                      style: Theme.of(ctx).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.practitioners
                        .take(6)
                        .map((d) => FilterChip(
                              selected: assigned?.userId == d.userId,
                              onSelected: (_) =>
                                  setSheetState(() => assigned = d),
                              label: Text(d.displayName),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: saving ||
                            nameCtrl.text.trim().isEmpty ||
                            symCtrl.text.trim().isEmpty
                        ? null
                        : () async {
                            setSheetState(() => saving = true);
                            final ok = await widget.onAddCase(
                              patientName: nameCtrl.text.trim(),
                              symptoms: symCtrl.text.trim(),
                              duration: durCtrl.text.trim(),
                              priority: priority,
                              clinicLocation: locCtrl.text.trim(),
                              assignedDoctorId: assigned?.userId ?? '',
                              assignedDoctorName: assigned?.displayName ?? '',
                              systolicBp: int.tryParse(bpSysCtrl.text),
                              diastolicBp: int.tryParse(bpDiaCtrl.text),
                              heartRate: int.tryParse(hrCtrl.text),
                              temperatureC: double.tryParse(tempCtrl.text),
                              spo2: int.tryParse(spo2Ctrl.text),
                            );
                            if (ctx.mounted) {
                              setSheetState(() => saving = false);
                              if (ok) Navigator.pop(ctx);
                            }
                          },
                    child: Text(saving ? 'Saving…' : 'Save Clinical Case'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNewPatientSheet() {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final bgCtrl = TextEditingController(text: 'O+');
    final phoneCtrl = TextEditingController();
    final locCtrl = TextEditingController(text: widget.defaultCity);
    final allergyCtrl = TextEditingController();
    final historyCtrl = TextEditingController();
    var gender = 'FEMALE';
    var consent = true;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Patient Intake Registration',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  onChanged: (_) => setSheetState(() {}),
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Age'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: bgCtrl,
                        decoration: const InputDecoration(labelText: 'Blood Group'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['FEMALE', 'MALE', 'OTHER']
                      .map((g) => FilterChip(
                            selected: gender == g,
                            onSelected: (_) => setSheetState(() => gender = g),
                            label: Text(g),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: phoneCtrl,
                        decoration: const InputDecoration(labelText: 'Phone'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: locCtrl,
                        decoration: const InputDecoration(labelText: 'City / Area'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: allergyCtrl,
                  decoration: const InputDecoration(labelText: 'Known Allergies'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: historyCtrl,
                  decoration: const InputDecoration(labelText: 'Medical History'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Patient consent obtained'),
                  value: consent,
                  onChanged: (v) => setSheetState(() => consent = v),
                ),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: saving || nameCtrl.text.trim().isEmpty
                        ? null
                        : () async {
                            setSheetState(() => saving = true);
                            final ok = await widget.onAddPatient(
                              fullName: nameCtrl.text.trim(),
                              age: int.tryParse(ageCtrl.text) ?? 0,
                              gender: gender,
                              village: locCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                              bloodGroup: bgCtrl.text.trim(),
                              history: historyCtrl.text.trim(),
                              allergies: allergyCtrl.text.trim(),
                              consent: consent,
                            );
                            if (ctx.mounted) {
                              setSheetState(() => saving = false);
                              if (ok) Navigator.pop(ctx);
                            }
                          },
                    child: Text(saving ? 'Saving…' : 'Save Patient Record'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Clinical Cases & Patients'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: FilterChip(
                  selected: _tab == 0,
                  onSelected: (_) => setState(() => _tab = 0),
                  label: Center(child: Text('Cases (${widget.cases.length})')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilterChip(
                  selected: _tab == 1,
                  onSelected: (_) => setState(() => _tab = 1),
                  label:
                      Center(child: Text('Patients (${widget.patients.length})')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _showNewCaseSheet,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New Case'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showNewPatientSheet,
                  icon: const Icon(Icons.person_add_rounded),
                  label: const Text('Intake'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_tab == 0) ...[
            if (widget.cases.isEmpty)
              const SpecEmptyState(
                title: 'No clinical cases yet',
                message:
                    'Log patient symptoms, vitals, and assign to a nearby medical practitioner.',
              )
            else
              ...widget.cases.map((c) {
                final prio = CasePriority.fromRaw(c.priority);
                final status = CaseStatus.fromRaw(c.status);
                final bg = (prio == CasePriority.urgent || prio == CasePriority.high)
                    ? SpecColors.emergencyBg
                    : (prio == CasePriority.medium
                        ? SpecColors.warningBg
                        : SpecColors.successBg);
                final fg = (prio == CasePriority.urgent || prio == CasePriority.high)
                    ? SpecColors.emergency
                    : (prio == CasePriority.medium
                        ? SpecColors.warning
                        : SpecColors.success);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: theme.colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => widget.onOpenCase(c),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${c.caseCode} • ${c.patientName}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SpecBadgePill(
                                  text: prio.label,
                                  containerColor: bg,
                                  contentColor: fg,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.symptoms,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SpecBadgePill(text: status.label),
                                if (c.assignedDoctorName.isNotEmpty)
                                  Text(
                                    'Care: ${c.assignedDoctorName}',
                                    style: theme.textTheme.labelSmall,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatShortDate(c.createdAtMs),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ] else ...[
            if (widget.patients.isEmpty)
              const SpecEmptyState(
                title: 'No patient intake records',
                message:
                    'Register patients with blood group, allergies and consent for streamlined triage.',
              )
            else
              ...widget.patients.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.fullName,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (p.bloodGroup.isNotEmpty)
                              SpecBadgePill(
                                text: 'Blood ${p.bloodGroup}',
                                containerColor: SpecColors.emergencyBg,
                                contentColor: SpecColors.emergency,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${p.age} yrs • ${p.gender} • ${p.village.isEmpty ? "No location" : p.village}',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (p.allergies.isNotEmpty)
                          Text(
                            'Allergies: ${p.allergies}',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: SpecColors.emergency),
                          ),
                      ],
                    ),
                  )),
          ],
        ],
      ),
    );
  }
}
