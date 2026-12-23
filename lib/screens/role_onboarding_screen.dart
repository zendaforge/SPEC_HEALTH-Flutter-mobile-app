import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/media_attachment_helper.dart';
import '../data/spec_location_helper.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';

class RoleOnboardingScreen extends StatefulWidget {
  final String initialName;
  final UserProfile? initialProfile;
  final List<VerificationDoc> verificationDocs;
  final Future<void> Function(
    VerificationDocType docType,
    String fileName,
    String mimeType,
    int sizeBytes,
    String base64,
  ) onUploadDoc;
  final Future<void> Function(String docId) onDeleteDoc;
  final void Function(String message) onNotify;
  final Future<bool> Function({
    required String displayName,
    required String phone,
    required String city,
    required String address,
    required String clinicName,
    required CareRole role,
    required String specialty,
    required String licenseNumber,
    required int consultationFeeNgn,
    required bool available,
    required double? latitude,
    required double? longitude,
    required String bio,
    required String bankName,
    required String accountNumber,
    required String accountName,
    required String? photoBase64,
  }) onSave;

  const RoleOnboardingScreen({
    super.key,
    required this.initialName,
    required this.initialProfile,
    this.verificationDocs = const [],
    required this.onUploadDoc,
    required this.onDeleteDoc,
    required this.onNotify,
    required this.onSave,
  });

  @override
  State<RoleOnboardingScreen> createState() => _RoleOnboardingScreenState();
}

class _RoleOnboardingScreenState extends State<RoleOnboardingScreen> {
  late CareRole _selectedRole;
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _clinicCtrl;
  late TextEditingController _licenseCtrl;
  late TextEditingController _feeCtrl;
  late TextEditingController _acctNoCtrl;
  late TextEditingController _acctNameCtrl;

  late String _specialty;
  String _bankName = '';
  String? _photoBase64;
  double? _lat;
  double? _lng;
  VerificationDocType _selectedDocType = VerificationDocType.license;
  bool _saving = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _selectedRole = CareRole.fromRaw(p?.careRole);
    _nameCtrl = TextEditingController(
      text: (p?.displayName.isNotEmpty == true)
          ? p!.displayName
          : widget.initialName,
    );
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _cityCtrl = TextEditingController(
      text: (p?.city.isNotEmpty == true) ? p!.city : kMajorCityPresets.first.name,
    );
    _clinicCtrl = TextEditingController(text: p?.clinicName ?? '');
    _licenseCtrl = TextEditingController(text: p?.licenseNumber ?? '');
    final initialFee = (p?.consultationFeeNgn ?? 0) > 0
        ? p!.consultationFeeNgn
        : _selectedRole.defaultFeeNgn;
    _feeCtrl = TextEditingController(text: initialFee.toString());
    _acctNoCtrl = TextEditingController(text: p?.accountNumber ?? '');
    _acctNameCtrl = TextEditingController(text: p?.accountName ?? '');
    _specialty = (p?.specialty.isNotEmpty == true)
        ? p!.specialty
        : kSpecMedicalSpecialties.first;
    _bankName = p?.bankName ?? '';
    _photoBase64 = p?.photoBase64;
    _lat = p?.latitude ?? kMajorCityPresets.first.lat;
    _lng = p?.longitude ?? kMajorCityPresets.first.lng;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _clinicCtrl.dispose();
    _licenseCtrl.dispose();
    _feeCtrl.dispose();
    _acctNoCtrl.dispose();
    _acctNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final b64 = await MediaAttachmentHelper.pickAndEncodeAvatar();
      if (b64 != null) {
        setState(() => _photoBase64 = b64);
        widget.onNotify('Profile photo ready.');
      }
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _pickDoc() async {
    try {
      final att = await MediaAttachmentHelper.pickDocumentBase64();
      if (att != null) {
        await widget.onUploadDoc(
          _selectedDocType,
          att.fileName,
          att.mimeType,
          att.sizeBytes,
          att.base64Data,
        );
      }
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _captureGps() async {
    setState(() => _locating = true);
    try {
      final c = await fetchCurrentCoordinates();
      setState(() {
        _lat = c.latitude;
        _lng = c.longitude;
        _cityCtrl.text =
            'GPS (${c.latitude.toStringAsFixed(2)}, ${c.longitude.toStringAsFixed(2)})';
      });
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().length < 2) return;
    setState(() => _saving = true);
    await widget.onSave(
      displayName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      address: '',
      clinicName: _clinicCtrl.text.trim(),
      role: _selectedRole,
      specialty: _selectedRole.isPractitioner ? _specialty : '',
      licenseNumber: _licenseCtrl.text.trim(),
      consultationFeeNgn: int.tryParse(_feeCtrl.text) ?? 0,
      available: true,
      latitude: _lat,
      longitude: _lng,
      bio: '',
      bankName: _bankName,
      accountNumber: _acctNoCtrl.text.trim(),
      accountName: _acctNameCtrl.text.trim(),
      photoBase64: _photoBase64,
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SpecBrandMark(subtitle: 'Account Setup'),
                  SpecThemeToggleButton(),
                ],
              ),
              const SizedBox(height: 16),

              // Profile photo picker
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: Stack(
                          children: [
                            SpecAvatarCircle(
                              name: _nameCtrl.text.isEmpty ? 'SH' : _nameCtrl.text,
                              role: _selectedRole,
                              size: 72,
                              photoBase64: _photoBase64,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.colorScheme.primary,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Photo',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          OutlinedButton(
                            onPressed: _pickPhoto,
                            child: Text(
                              _photoBase64 != null ? 'Change Photo' : 'Upload Photo',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Role selector
              Text(
                'Account Type',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CareRole.selectableRoles.map((role) {
                  final selected = role == _selectedRole;
                  return FilterChip(
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedRole = role;
                        if (role.isPractitioner &&
                            (int.tryParse(_feeCtrl.text) ?? 0) == 0) {
                          _feeCtrl.text = role.defaultFeeNgn.toString();
                        }
                      });
                    },
                    avatar: Icon(
                      selected ? Icons.check_circle_rounded : roleIcon(role),
                      size: 16,
                      color: selected
                          ? theme.colorScheme.primary
                          : roleAccentColor(role),
                    ),
                    label: Text(role.shortLabel),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: kMajorCityPresets.any((c) => c.name == _cityCtrl.text)
                          ? _cityCtrl.text
                          : null,
                      decoration: InputDecoration(
                        labelText: _cityCtrl.text.isEmpty
                            ? 'City / Area'
                            : _cityCtrl.text,
                      ),
                      items: kMajorCityPresets
                          .map((p) => DropdownMenuItem(
                                value: p.name,
                                child: Text(p.name, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        final p = kMajorCityPresets.firstWhere((e) => e.name == v);
                        setState(() {
                          _cityCtrl.text = p.name;
                          _lat = p.lat;
                          _lng = p.lng;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _locating ? null : _captureGps,
                      child: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded),
                    ),
                  ),
                ],
              ),

              if (_selectedRole.isPractitioner) ...[
                const SizedBox(height: 18),
                Text(
                  'Practice & Specialty',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kSpecMedicalSpecialties.contains(_specialty)
                      ? _specialty
                      : kSpecMedicalSpecialties.first,
                  decoration: const InputDecoration(labelText: 'Area of Specialty'),
                  items: kSpecMedicalSpecialties
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _specialty = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _clinicCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Hospital / Clinic / Lab Name',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _licenseCtrl,
                        decoration: const InputDecoration(labelText: 'License No.'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _feeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Service Fee (₦)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Verification documents
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.upload_file_rounded,
                              color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Verification Documents',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: VerificationDocType.values
                            .map((dt) => FilterChip(
                                  selected: _selectedDocType == dt,
                                  onSelected: (_) =>
                                      setState(() => _selectedDocType = dt),
                                  label: Text(dt.label),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _pickDoc,
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: Text('Upload ${_selectedDocType.label}'),
                      ),
                      ...widget.verificationDocs.map((doc) => Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.description_rounded,
                                    color: SpecColors.success, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc.fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelMedium,
                                      ),
                                      Text(
                                        '${VerificationDocType.fromRaw(doc.docType).label} • ${formatFileSize(doc.sizeBytes)}',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => widget.onDeleteDoc(doc.id),
                                  icon: const Icon(Icons.delete_rounded, size: 18),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Payout Bank Account
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_balance_rounded,
                              color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Payout Bank Account',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: kSpecNigerianBanks.contains(_bankName)
                            ? _bankName
                            : null,
                        decoration: const InputDecoration(labelText: 'Bank Name'),
                        items: kSpecNigerianBanks
                            .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                            .toList(),
                        onChanged: (v) => setState(() => _bankName = v ?? ''),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _acctNoCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 12,
                        decoration: const InputDecoration(
                          labelText: 'Account Number',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _acctNameCtrl,
                        decoration: const InputDecoration(labelText: 'Account Name'),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete Setup'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
