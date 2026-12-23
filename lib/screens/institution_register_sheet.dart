import 'package:flutter/material.dart';
import '../data/spec_location_helper.dart';
import '../data/spec_models.dart';

Future<void> showInstitutionRegisterSheet({
  required BuildContext context,
  required String defaultCity,
  required double? defaultLat,
  required double? defaultLng,
  required Future<bool> Function({
    required String name,
    required InstitutionType type,
    required String licenseNumber,
    required String hotline,
    required String emergencyHotline,
    required String city,
    required String address,
    required String operatingHours,
    required String servicesSummary,
    required String capacityNote,
    required bool acceptingEmergency,
    required int consultationFeeNgn,
    required double? latitude,
    required double? longitude,
  }) onSubmit,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _InstitutionRegisterContent(
      defaultCity: defaultCity,
      defaultLat: defaultLat,
      defaultLng: defaultLng,
      onSubmit: onSubmit,
    ),
  );
}

class _InstitutionRegisterContent extends StatefulWidget {
  final String defaultCity;
  final double? defaultLat;
  final double? defaultLng;
  final Future<bool> Function({
    required String name,
    required InstitutionType type,
    required String licenseNumber,
    required String hotline,
    required String emergencyHotline,
    required String city,
    required String address,
    required String operatingHours,
    required String servicesSummary,
    required String capacityNote,
    required bool acceptingEmergency,
    required int consultationFeeNgn,
    required double? latitude,
    required double? longitude,
  }) onSubmit;

  const _InstitutionRegisterContent({
    required this.defaultCity,
    required this.defaultLat,
    required this.defaultLng,
    required this.onSubmit,
  });

  @override
  State<_InstitutionRegisterContent> createState() =>
      _InstitutionRegisterContentState();
}

class _InstitutionRegisterContentState
    extends State<_InstitutionRegisterContent> {
  final _nameCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _hotlineCtrl = TextEditingController();
  final _emgCtrl = TextEditingController(text: '112');
  late final TextEditingController _cityCtrl;
  final _addrCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController(text: '24/7');
  final _servicesCtrl = TextEditingController();
  final _capCtrl = TextEditingController();
  final _feeCtrl = TextEditingController(text: '10000');

  InstitutionType _type = InstitutionType.hospital;
  bool _acceptingEr = true;
  double? _lat;
  double? _lng;
  String _gpsNote = 'Coordinates ready for nearby search';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _cityCtrl = TextEditingController(
      text: widget.defaultCity.isEmpty
          ? kMajorCityPresets.first.name
          : widget.defaultCity,
    );
    _lat = widget.defaultLat ?? kMajorCityPresets.first.lat;
    _lng = widget.defaultLng ?? kMajorCityPresets.first.lng;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _licenseCtrl.dispose();
    _hotlineCtrl.dispose();
    _emgCtrl.dispose();
    _cityCtrl.dispose();
    _addrCtrl.dispose();
    _hoursCtrl.dispose();
    _servicesCtrl.dispose();
    _capCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Register Healthcare Institution',
                style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Add your hospital, clinic, diagnostic lab, pharmacy, or emergency center to SPEC_HEALTH.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: InstitutionType.values
                  .map((t) => FilterChip(
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                        label: Text(t.shortLabel),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Facility Name *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _licenseCtrl,
              decoration: const InputDecoration(
                labelText: 'Accreditation / License No.',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hotlineCtrl,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    decoration:
                        const InputDecoration(labelText: 'Main Hotline *'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _emgCtrl,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Emergency Line'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'City *'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _feeCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Base Fee (NGN)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addrCtrl,
              decoration: const InputDecoration(labelText: 'Street Address'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hoursCtrl,
              decoration: const InputDecoration(
                labelText: 'Operating Hours (e.g., 24/7)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _servicesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Services (e.g., MRI, Blood Tests, ICU)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _capCtrl,
              decoration: const InputDecoration(
                labelText: 'Capacity / Status (e.g., 8 ER beds open)',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Accepting 24/7 Emergencies'),
              value: _acceptingEr,
              onChanged: (v) => setState(() => _acceptingEr = v),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final c = await fetchCurrentCoordinates();
                  setState(() {
                    _lat = c.latitude;
                    _lng = c.longitude;
                    _gpsNote =
                        'GPS captured (${c.latitude.toStringAsFixed(4)}, ${c.longitude.toStringAsFixed(4)})';
                  });
                } catch (e) {
                  setState(() {
                    _gpsNote = e.toString().replaceFirst('Exception: ', '');
                  });
                }
              },
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('Capture Facility GPS'),
            ),
            const SizedBox(height: 4),
            Text(_gpsNote, style: theme.textTheme.bodySmall),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _saving ||
                        _nameCtrl.text.trim().length < 2 ||
                        _cityCtrl.text.trim().isEmpty ||
                        _hotlineCtrl.text.trim().length < 3
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        final ok = await widget.onSubmit(
                          name: _nameCtrl.text.trim(),
                          type: _type,
                          licenseNumber: _licenseCtrl.text.trim(),
                          hotline: _hotlineCtrl.text.trim(),
                          emergencyHotline: _emgCtrl.text.trim(),
                          city: _cityCtrl.text.trim(),
                          address: _addrCtrl.text.trim(),
                          operatingHours: _hoursCtrl.text.trim(),
                          servicesSummary: _servicesCtrl.text.trim(),
                          capacityNote: _capCtrl.text.trim(),
                          acceptingEmergency: _acceptingEr,
                          consultationFeeNgn: int.tryParse(_feeCtrl.text) ?? 0,
                          latitude: _lat,
                          longitude: _lng,
                        );
                        if (mounted) {
                          setState(() => _saving = false);
                        }
                        if (ok && context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Register Facility'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
