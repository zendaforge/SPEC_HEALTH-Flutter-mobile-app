import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/spec_models.dart';

class CaseDetailScreen extends StatefulWidget {
  final ClinicalCase clinicalCase;
  final VoidCallback onBack;
  final void Function(CaseStatus status, String notes, String rx) onSave;

  const CaseDetailScreen({
    super.key,
    required this.clinicalCase,
    required this.onBack,
    required this.onSave,
  });

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  late CaseStatus _status;
  late TextEditingController _notesCtrl;
  late TextEditingController _rxCtrl;

  @override
  void initState() {
    super.initState();
    _status = CaseStatus.fromRaw(widget.clinicalCase.status);
    _notesCtrl = TextEditingController(text: widget.clinicalCase.notes);
    _rxCtrl = TextEditingController(text: widget.clinicalCase.prescriptions);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _rxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.clinicalCase;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(c.caseCode.isEmpty ? 'Case Detail' : c.caseCode),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.patientName, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      SpecBadgePill(text: CasePriority.fromRaw(c.priority).label),
                      SpecBadgePill(text: _status.label),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Symptoms', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 2),
                  Text(c.symptoms, style: theme.textTheme.bodyMedium),
                  if (c.clinicLocation.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Location: ${c.clinicLocation}',
                        style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recorded Vitals',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('BP: ${c.systolicBp ?? "—"}/${c.diastolicBp ?? "—"} mmHg'),
                      Text('HR: ${c.heartRate ?? "—"} bpm'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Temp: ${c.temperatureC ?? "—"} °C'),
                      Text('SpO₂: ${c.spo2 ?? "—"} %'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Update Case Status',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: CaseStatus.values
                  .map((st) => FilterChip(
                        selected: _status == st,
                        onSelected: (_) => setState(() => _status = st),
                        label: Text(st.label),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Clinical Assessment Notes'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rxCtrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Prescriptions & Care Plan'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => widget.onSave(
                  _status,
                  _notesCtrl.text.trim(),
                  _rxCtrl.text.trim(),
                ),
                child: const Text('Save Case Updates'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
