import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'spec_crypto.dart';
import 'spec_models.dart';
import 'spec_repository.dart';
import 'spec_seed_data.dart';

/// Full-featured, persistent local/offline SPEC_HEALTH repository.
/// Stores all state in SharedPreferences and emits real-time broadcast updates.
/// Powers seamless testing & offline preview before Firebase config files are added.
class LocalSpecRepository implements SpecRepository {
  static const _storageKey = 'spec_health_local_db_v1';
  static const _uuid = Uuid();

  final Map<String, UserProfile> _users = {};
  final Map<String, DirectoryEntry> _directory = {};
  final Map<String, Institution> _institutions = {};
  final Map<String, EmergencyProfile> _emergencyProfiles = {};
  final Map<String, EmergencyAlert> _emergencies = {};
  final Map<String, Consultation> _consultations = {};
  final Map<String, List<ConsultationMessage>> _messages = {};
  final Map<String, PatientRecord> _patients = {};
  final Map<String, ClinicalCase> _cases = {};
  final Map<String, PaymentRecord> _payments = {};
  final Map<String, ComplaintTicket> _complaints = {};
  final Map<String, NotificationItem> _notifications = {};
  final Map<String, SubscriptionRecord> _subscriptions = {};
  final Map<String, WalletAccount> _wallets = {};
  final Map<String, WithdrawalRequest> _withdrawals = {};
  final Map<String, VerificationDoc> _verificationDocs = {};

  final StreamController<int> _changeBus = StreamController<int>.broadcast();
  final StreamController<CallSignal> _signalBus =
      StreamController<CallSignal>.broadcast();

  bool _initialized = false;
  int _rev = 0;

  @override
  bool get isLiveFirebase => false;

  Future<void> init(String seedOwnerId, String seedOwnerName) async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _loadFromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedDefaults(seedOwnerId, seedOwnerName);
      }
    } else {
      _seedDefaults(seedOwnerId, seedOwnerName);
      await _persist();
    }
    _emit();
  }

  void _seedDefaults(String ownerId, String ownerName) {
    for (final u in SpecSeedData.users()) {
      _users[u.userId] = u;
    }
    for (final d in SpecSeedData.directory()) {
      _directory[d.userId] = d;
    }
    for (final i in SpecSeedData.institutions()) {
      _institutions[i.id] = i;
    }
    for (final e in SpecSeedData.emergencies()) {
      _emergencies[e.id] = e;
    }
    for (final p in SpecSeedData.patients(ownerId)) {
      _patients[p.id] = p;
    }
    for (final c in SpecSeedData.cases(ownerId)) {
      _cases[c.id] = c;
    }
    for (final t in SpecSeedData.complaints(ownerId, ownerName)) {
      _complaints[t.id] = t;
    }
    for (final n in SpecSeedData.notifications(ownerId)) {
      _notifications[n.id] = n;
    }
    for (final w in SpecSeedData.withdrawals()) {
      _withdrawals[w.id] = w;
    }
  }

  void _emit() {
    _rev++;
    if (!_changeBus.isClosed) _changeBus.add(_rev);
  }

  Future<void> _persist() async {
    _emit();
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'users': _users.map((k, v) => MapEntry(k, v.toMap())),
      'directory': _directory.map((k, v) => MapEntry(k, v.toMap())),
      'institutions': _institutions.map((k, v) => MapEntry(k, v.toMap())),
      'emergencyProfiles':
          _emergencyProfiles.map((k, v) => MapEntry(k, v.toMap())),
      'emergencies': _emergencies.map((k, v) => MapEntry(k, v.toMap())),
      'consultations': _consultations.map((k, v) => MapEntry(k, v.toMap())),
      'messages': _messages.map(
        (k, v) => MapEntry(k, v.map((m) => m.toMap()).toList()),
      ),
      'patients': _patients.map((k, v) => MapEntry(k, v.toMap())),
      'cases': _cases.map((k, v) => MapEntry(k, v.toMap())),
      'payments': _payments.map((k, v) => MapEntry(k, v.toMap())),
      'complaints': _complaints.map((k, v) => MapEntry(k, v.toMap())),
      'notifications': _notifications.map((k, v) => MapEntry(k, v.toMap())),
      'subscriptions': _subscriptions.map((k, v) => MapEntry(k, v.toMap())),
      'wallets': _wallets.map((k, v) => MapEntry(k, v.toMap())),
      'withdrawals': _withdrawals.map((k, v) => MapEntry(k, v.toMap())),
      'verificationDocs':
          _verificationDocs.map((k, v) => MapEntry(k, v.toMap())),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  void _loadFromJson(Map<String, dynamic> data) {
    void loadMap<T>(
      String key,
      Map<String, T> target,
      T Function(Map<String, dynamic>, String id) fromMap,
    ) {
      final raw = data[key];
      if (raw is Map) {
        raw.forEach((k, v) {
          if (v is Map) {
            target[k.toString()] =
                fromMap(Map<String, dynamic>.from(v), k.toString());
          }
        });
      }
    }

    loadMap('users', _users, (m, id) => UserProfile.fromMap(m, id: id));
    loadMap('directory', _directory,
        (m, id) => DirectoryEntry.fromMap(m, id: id));
    loadMap('institutions', _institutions,
        (m, id) => Institution.fromMap(m, id: id));
    loadMap('emergencyProfiles', _emergencyProfiles,
        (m, id) => EmergencyProfile.fromMap(m, id: id));
    loadMap('emergencies', _emergencies,
        (m, id) => EmergencyAlert.fromMap(m, id: id));
    loadMap('consultations', _consultations,
        (m, id) => Consultation.fromMap(m, id: id));
    loadMap('patients', _patients, (m, id) => PatientRecord.fromMap(m, id: id));
    loadMap('cases', _cases, (m, id) => ClinicalCase.fromMap(m, id: id));
    loadMap('payments', _payments, (m, id) => PaymentRecord.fromMap(m, id: id));
    loadMap('complaints', _complaints,
        (m, id) => ComplaintTicket.fromMap(m, id: id));
    loadMap('notifications', _notifications,
        (m, id) => NotificationItem.fromMap(m, id: id));
    loadMap('subscriptions', _subscriptions,
        (m, id) => SubscriptionRecord.fromMap(m, id: id));
    loadMap('wallets', _wallets, (m, id) => WalletAccount.fromMap(m, id: id));
    loadMap('withdrawals', _withdrawals,
        (m, id) => WithdrawalRequest.fromMap(m, id: id));
    loadMap('verificationDocs', _verificationDocs,
        (m, id) => VerificationDoc.fromMap(m, id: id));

    final rawMsgs = data['messages'];
    if (rawMsgs is Map) {
      rawMsgs.forEach((k, v) {
        if (v is List) {
          _messages[k.toString()] = v
              .whereType<Map>()
              .map((m) => ConsultationMessage.fromMap(
                    Map<String, dynamic>.from(m),
                    id: m['id']?.toString() ?? '',
                  ))
              .toList();
        }
      });
    }
  }

  Stream<T> _reactive<T>(T Function() builder) {
    final controller = StreamController<T>.broadcast();
    StreamSubscription<int>? sub;
    controller.onListen = () {
      controller.add(builder());
      sub = _changeBus.stream.listen((_) {
        if (!controller.isClosed) controller.add(builder());
      });
    };
    controller.onCancel = () async {
      await sub?.cancel();
      sub = null;
    };
    return controller.stream;
  }

  String _makeId(String prefix) =>
      '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4().substring(0, 6)}';

  int _now() => DateTime.now().millisecondsSinceEpoch;

  // ---------------- PROFILE & DIRECTORY ----------------

  @override
  Stream<UserProfile?> observeProfile(String userId) =>
      _reactive(() => _users[userId]);

  Future<void> seedSessionUserIfMissing(SpecAuthUser user, CareRole role) async {
    await init(user.uid, user.displayName);
    if (!_users.containsKey(user.uid)) {
      final now = _now();
      final isAdmin = role == CareRole.admin ||
          kAdminEmails.contains(user.email.toLowerCase());
      _users[user.uid] = UserProfile(
        id: user.uid,
        userId: user.uid,
        displayName: user.displayName,
        email: user.email,
        city: 'Lagos (Victoria Island)',
        careRole: isAdmin ? CareRole.admin.wireName : role.wireName,
        specialty: role.isPractitioner ? 'General Practice' : '',
        consultationFeeNgn: role.defaultFeeNgn,
        available: true,
        latitude: 6.4281,
        longitude: 3.4219,
        approvalStatus: 'APPROVED',
        licenceStatus: role.isPractitioner ? 'VERIFIED' : 'NOT_APPLICABLE',
        subscriptionExpiresAtMs:
            isAdmin ? now + 365 * 86400 * 1000 : 0,
        roleConfirmed: isAdmin || role == CareRole.doctor,
        createdAtMs: now,
        updatedAtMs: now,
      );
      if (role.isPractitioner) {
        _directory[user.uid] = DirectoryEntry(
          id: user.uid,
          userId: user.uid,
          displayName: user.displayName,
          careRole: role.wireName,
          specialty: 'General Practice',
          city: 'Lagos (Victoria Island)',
          licenceStatus: 'VERIFIED',
          approvalStatus: 'APPROVED',
          consultationFeeNgn: role.defaultFeeNgn,
          available: true,
          latitude: 6.4281,
          longitude: 3.4219,
          createdAtMs: now,
          updatedAtMs: now,
        );
        _wallets.putIfAbsent(
          user.uid,
          () => WalletAccount(
            id: user.uid,
            userId: user.uid,
            ownerName: user.displayName,
            ownerRole: role.wireName,
            balanceNgn: 35000,
            totalEarnedNgn: 80000,
            totalWithdrawnNgn: 45000,
            bankName: 'Guaranty Trust Bank (GTBank)',
            accountNumber: '0234567891',
            accountName: user.displayName,
          ),
        );
      }
      await _persist();
    }
  }

  @override
  Future<void> saveProfileAndDirectory({
    required String userId,
    required String displayName,
    required String email,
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
    String bio = '',
    String bankName = '',
    String accountNumber = '',
    String accountName = '',
    String? photoBase64,
  }) async {
    final now = _now();
    final safeRole = role == CareRole.admin ? CareRole.patient : role;
    final safeName =
        displayName.trim().isEmpty ? 'SPEC_HEALTH Member' : displayName.trim();
    final licenceStatus = safeRole.isPractitioner && licenseNumber.isNotEmpty
        ? 'PENDING'
        : 'NOT_APPLICABLE';
    final existing = _users[userId];
    _users[userId] = (existing ?? UserProfile(id: userId, userId: userId, createdAtMs: now))
        .copyWith(
      displayName: safeName,
      email: email.trim(),
      phone: phone.trim(),
      city: city.trim(),
      address: address.trim(),
      clinicName: clinicName.trim(),
      careRole: safeRole.wireName,
      specialty: specialty.trim(),
      licenseNumber: licenseNumber.trim(),
      consultationFeeNgn: consultationFeeNgn,
      available: available,
      latitude: latitude,
      longitude: longitude,
      licenceStatus: existing?.licenceStatus == 'VERIFIED'
          ? 'VERIFIED'
          : licenceStatus,
      bankName: bankName.trim(),
      accountNumber: accountNumber.trim(),
      accountName: accountName.trim(),
      photoBase64: photoBase64,
      roleConfirmed: true,
      updatedAtMs: now,
    );

    final existingDir = _directory[userId];
    _directory[userId] = (existingDir ??
            DirectoryEntry(
              id: userId,
              userId: userId,
              licenceStatus: licenceStatus,
              approvalStatus: 'APPROVED',
              createdAtMs: now,
            ))
        .copyWith(
      displayName: safeName,
      careRole: safeRole.wireName,
      specialty: specialty.trim(),
      clinicName: clinicName.trim(),
      city: city.trim(),
      contactPhone: safeRole.isPractitioner ? phone.trim() : '',
      licenseNumber: licenseNumber.trim(),
      consultationFeeNgn: consultationFeeNgn,
      available: available,
      latitude: latitude,
      longitude: longitude,
      photoBase64: photoBase64,
      bio: bio.trim(),
      updatedAtMs: now,
    );

    if (safeRole.isPractitioner) {
      await ensureWalletAndSyncBank(
        userId: userId,
        ownerName: safeName,
        ownerRole: safeRole,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
      );
    }
    await _persist();
  }

  @override
  Future<void> toggleAvailability(String userId, bool available) async {
    final now = _now();
    if (_users.containsKey(userId)) {
      _users[userId] =
          _users[userId]!.copyWith(available: available, updatedAtMs: now);
    }
    if (_directory.containsKey(userId)) {
      _directory[userId] =
          _directory[userId]!.copyWith(available: available, updatedAtMs: now);
    }
    await _persist();
  }

  @override
  Future<void> updateMyLocation(
    String userId,
    String city,
    double lat,
    double lng,
  ) async {
    final now = _now();
    if (_users.containsKey(userId)) {
      _users[userId] = _users[userId]!.copyWith(
        city: city,
        latitude: lat,
        longitude: lng,
        updatedAtMs: now,
      );
    }
    if (_directory.containsKey(userId)) {
      _directory[userId] = _directory[userId]!.copyWith(
        city: city,
        latitude: lat,
        longitude: lng,
        updatedAtMs: now,
      );
    }
    await _persist();
  }

  @override
  Stream<List<DirectoryEntry>> observeDirectory(String userId) =>
      _reactive(() => _directory.values.toList());

  // ---------------- INSTITUTIONS ----------------

  @override
  Stream<List<Institution>> observeInstitutions(String userId) =>
      _reactive(() => _institutions.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> registerInstitution({
    required String ownerId,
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
  }) async {
    final id = _makeId('inst');
    final now = _now();
    _institutions[id] = Institution(
      id: id,
      ownerId: ownerId,
      name: name.trim(),
      institutionType: type.wireName,
      licenseNumber: licenseNumber.trim(),
      hotline: hotline.trim(),
      emergencyHotline: emergencyHotline.trim(),
      city: city.trim(),
      address: address.trim(),
      operatingHours: operatingHours.trim().isEmpty ? '24/7' : operatingHours.trim(),
      servicesSummary: servicesSummary.trim(),
      capacityNote: capacityNote.trim(),
      acceptingEmergency: acceptingEmergency,
      consultationFeeNgn: consultationFeeNgn,
      verificationStatus: 'REGISTERED',
      latitude: latitude,
      longitude: longitude,
      createdAtMs: now,
      updatedAtMs: now,
    );
    await _persist();
  }

  @override
  Future<void> verifyInstitution(String institutionId, String status) async {
    final inst = _institutions[institutionId];
    if (inst != null) {
      _institutions[institutionId] =
          inst.copyWith(verificationStatus: status, updatedAtMs: _now());
      await _persist();
    }
  }

  // ---------------- EMERGENCY ----------------

  @override
  Stream<EmergencyProfile?> observeEmergencyProfile(String userId) =>
      _reactive(() => _emergencyProfiles[userId]);

  @override
  Future<void> saveEmergencyProfile({
    required String userId,
    required String fullName,
    required String bloodGroup,
    required String genotype,
    required String allergies,
    required String chronicConditions,
    required String currentMedications,
    required String emergencyContactName,
    required String emergencyContactPhone,
    required String preferredHospital,
    required String medicalNotes,
    required bool organDonor,
  }) async {
    _emergencyProfiles[userId] = EmergencyProfile(
      id: userId,
      userId: userId,
      fullName: fullName.trim(),
      bloodGroup: bloodGroup,
      genotype: genotype.trim(),
      allergies: allergies.trim(),
      chronicConditions: chronicConditions.trim(),
      currentMedications: currentMedications.trim(),
      emergencyContactName: emergencyContactName.trim(),
      emergencyContactPhone: emergencyContactPhone.trim(),
      preferredHospital: preferredHospital.trim(),
      medicalNotes: medicalNotes.trim(),
      organDonor: organDonor,
      updatedAtMs: _now(),
    );
    await _persist();
  }

  @override
  Stream<List<EmergencyAlert>> observeActiveEmergencies(String userId) =>
      _reactive(() => _emergencies.values
          .where((e) => e.status == 'ACTIVE' || e.status == 'RESPONDING')
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<EmergencyAlert>> observeMyEmergencies(String userId) =>
      _reactive(() => _emergencies.values
          .where((e) => e.requesterId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> createEmergencyAlert({
    required String requesterId,
    required String requesterName,
    required EmergencyCategory category,
    required EmergencySeverity severity,
    required String description,
    required String contactPhone,
    required String city,
    required String bloodGroup,
    required String allergies,
    required double? latitude,
    required double? longitude,
  }) async {
    final id = _makeId('emg');
    final now = _now();
    _emergencies[id] = EmergencyAlert(
      id: id,
      requesterId: requesterId,
      requesterName: requesterName,
      category: category.wireName,
      severity: severity.wireName,
      status: EmergencyStatus.active.wireName,
      description: description.trim(),
      contactPhone: contactPhone.trim(),
      city: city.trim(),
      bloodGroup: bloodGroup,
      allergies: allergies,
      latitude: latitude,
      longitude: longitude,
      createdAtMs: now,
      updatedAtMs: now,
    );
    await _persist();
  }

  @override
  Future<void> respondToEmergency(
    EmergencyAlert alert,
    String responderId,
    String responderName,
    CareRole responderRole,
  ) async {
    final existing = _emergencies[alert.id] ?? alert;
    _emergencies[alert.id] = existing.copyWith(
      status: EmergencyStatus.responding.wireName,
      responderId: responderId,
      responderName: responderName,
      responderRole: responderRole.wireName,
      updatedAtMs: _now(),
    );
    _addLocalNotification(
      recipientId: alert.requesterId,
      title: 'Responder En Route',
      body: '$responderName (${responderRole.shortLabel}) accepted your SOS alert.',
      category: 'EMERGENCY',
    );
    await _persist();
  }

  @override
  Future<void> updateEmergencyStatus(
    String alertId,
    EmergencyStatus status,
  ) async {
    final existing = _emergencies[alertId];
    if (existing != null) {
      _emergencies[alertId] =
          existing.copyWith(status: status.wireName, updatedAtMs: _now());
      await _persist();
    }
  }

  // ---------------- CONSULTATIONS & MESSAGES ----------------

  @override
  Stream<List<Consultation>> observeConsultations(String userId) =>
      _reactive(() => _consultations.values
          .where((c) => c.participantIds.contains(userId))
          .toList()
        ..sort((a, b) => (b.lastMessageAtMs ?? b.updatedAtMs ?? 0)
            .compareTo(a.lastMessageAtMs ?? a.updatedAtMs ?? 0)));

  @override
  Future<Consultation> getOrCreateConsultation({
    required String myUid,
    required String myName,
    required String peerUid,
    required String peerName,
    required CareRole peerRole,
    required String specialty,
    String subject = '',
    int feeNgn = 0,
    String initialMessage = '',
  }) async {
    for (final c in _consultations.values) {
      if (c.participantIds.contains(myUid) &&
          c.participantIds.contains(peerUid)) {
        return c;
      }
    }
    final id = _makeId('cns');
    final now = _now();
    final ref = 'SH-${_uuid.v4().substring(0, 6).toUpperCase()}';
    final room = Consultation(
      id: id,
      participantIds: [myUid, peerUid],
      patientId: myUid,
      patientName: myName,
      doctorId: peerUid,
      doctorName: peerName,
      doctorRole: peerRole.wireName,
      specialty: specialty,
      consultationReference: ref,
      subject: subject.isNotEmpty ? subject : 'Consultation with $peerName',
      status: ConsultationStatus.active.wireName,
      lastMessage: initialMessage.isNotEmpty
          ? initialMessage
          : 'Encrypted room opened. Say hello!',
      lastMessageAtMs: now,
      feeNgn: feeNgn,
      paymentStatus: 'UNPAID',
      createdAtMs: now,
      updatedAtMs: now,
    );
    _consultations[id] = room;
    _messages[id] = [];

    if (initialMessage.isNotEmpty) {
      await sendMessage(
        consultation: room,
        senderId: myUid,
        senderName: myName,
        senderRole: CareRole.patient,
        body: initialMessage,
        messageType: MessageType.text,
      );
    } else {
      // Friendly welcome message from practitioner in preview mode
      final welcome = await SpecCrypto.encrypt(
        plaintext:
            'Hello $myName, I am $peerName ($specialty). How can I help you today? (End-to-end AES-256-GCM encrypted)',
        consultationId: id,
        patientId: myUid,
        doctorId: peerUid,
      );
      _messages[id]!.add(
        ConsultationMessage(
          id: _makeId('msg'),
          participantIds: [myUid, peerUid],
          senderId: peerUid,
          senderRole: peerRole.wireName,
          senderName: peerName,
          body: welcome,
          messageType: MessageType.text.wireName,
          encrypted: true,
          createdAtMs: now,
        ),
      );
    }

    await _persist();
    return room;
  }

  @override
  Stream<List<ConsultationMessage>> observeMessages(
    String userId,
    Consultation consultation,
  ) {
    final controller = StreamController<List<ConsultationMessage>>.broadcast();
    StreamSubscription<int>? sub;

    Future<void> emitDecrypted() async {
      final rawList = _messages[consultation.id] ?? const [];
      final out = <ConsultationMessage>[];
      for (final m in rawList) {
        final plain = m.encrypted
            ? await SpecCrypto.decryptIfNeeded(
                raw: m.body,
                consultationId: consultation.id,
                patientId: consultation.patientId,
                doctorId: consultation.doctorId,
              )
            : m.body;
        out.add(ConsultationMessage(
          id: m.id,
          participantIds: m.participantIds,
          senderId: m.senderId,
          senderRole: m.senderRole,
          senderName: m.senderName,
          body: plain,
          messageType: m.messageType,
          encrypted: m.encrypted,
          callType: m.callType,
          callStatus: m.callStatus,
          callDurationSec: m.callDurationSec,
          attachmentName: m.attachmentName,
          attachmentMimeType: m.attachmentMimeType,
          attachmentSizeBytes: m.attachmentSizeBytes,
          attachmentBase64: m.attachmentBase64,
          audioDurationSec: m.audioDurationSec,
          createdAtMs: m.createdAtMs,
        ));
      }
      if (!controller.isClosed) controller.add(out);
    }

    controller.onListen = () {
      emitDecrypted();
      sub = _changeBus.stream.listen((_) => emitDecrypted());
    };
    controller.onCancel = () async {
      await sub?.cancel();
      sub = null;
    };
    return controller.stream;
  }

  @override
  Future<void> sendMessage({
    required Consultation consultation,
    required String senderId,
    required String senderName,
    required CareRole senderRole,
    required String body,
    required MessageType messageType,
    String? callType,
    String? callStatus,
    int? callDurationSec,
  }) async {
    final now = _now();
    final encryptedBody = await SpecCrypto.encrypt(
      plaintext: body,
      consultationId: consultation.id,
      patientId: consultation.patientId,
      doctorId: consultation.doctorId,
    );
    final msg = ConsultationMessage(
      id: _makeId('msg'),
      participantIds: consultation.participantIds,
      senderId: senderId,
      senderRole: senderRole.wireName,
      senderName: senderName,
      body: encryptedBody,
      messageType: messageType.wireName,
      encrypted: true,
      callType: callType,
      callStatus: callStatus,
      callDurationSec: callDurationSec,
      createdAtMs: now,
    );
    _messages.putIfAbsent(consultation.id, () => []).add(msg);
    final room = _consultations[consultation.id] ?? consultation;
    _consultations[consultation.id] = room.copyWith(
      lastMessage: body.length > 90 ? body.substring(0, 90) : body,
      lastMessageAtMs: now,
      updatedAtMs: now,
    );
    await _persist();
  }

  @override
  Future<void> sendAttachmentMessage({
    required Consultation consultation,
    required String senderId,
    required String senderName,
    required CareRole senderRole,
    required MessageType messageType,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String base64Data,
    int? audioDurationSec,
  }) async {
    final now = _now();
    final label = messageType == MessageType.voiceNote
        ? 'Voice note (${formatDuration(audioDurationSec ?? 0)})'
        : 'File: $fileName';
    final msg = ConsultationMessage(
      id: _makeId('msg'),
      participantIds: consultation.participantIds,
      senderId: senderId,
      senderRole: senderRole.wireName,
      senderName: senderName,
      body: label,
      messageType: messageType.wireName,
      encrypted: false,
      attachmentName: fileName,
      attachmentMimeType: mimeType,
      attachmentSizeBytes: sizeBytes,
      attachmentBase64: base64Data,
      audioDurationSec: audioDurationSec,
      createdAtMs: now,
    );
    _messages.putIfAbsent(consultation.id, () => []).add(msg);
    final room = _consultations[consultation.id] ?? consultation;
    _consultations[consultation.id] = room.copyWith(
      lastMessage: label,
      lastMessageAtMs: now,
      updatedAtMs: now,
    );
    await _persist();
  }

  // ---------------- CALL SIGNALS ----------------

  @override
  Stream<CallSignal> observeIncomingCallSignals(String userId) =>
      _signalBus.stream.where((s) => s.recipientId == userId);

  @override
  Future<void> publishCallSignal({
    required String consultationId,
    required String senderId,
    required String recipientId,
    required String type,
    required String callType,
    required String callerName,
    required String payloadJson,
  }) async {
    _signalBus.add(CallSignal(
      signalId: _makeId('sig'),
      consultationId: consultationId,
      senderId: senderId,
      recipientId: recipientId,
      type: type,
      callType: callType,
      callerName: callerName,
      payloadJson: payloadJson,
      createdAtMs: _now(),
    ));
  }

  @override
  Future<void> deleteCallSignalQuietly(String signalId) async {}

  // ---------------- PATIENTS & CASES ----------------

  @override
  Stream<List<PatientRecord>> observePatients(String userId) =>
      _reactive(() => _patients.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> addPatient({
    required String ownerId,
    required String fullName,
    required int age,
    required String gender,
    required String village,
    required String phone,
    required String bloodGroup,
    required String history,
    required String allergies,
    required bool consent,
  }) async {
    final id = _makeId('pat');
    _patients[id] = PatientRecord(
      id: id,
      ownerId: ownerId,
      fullName: fullName,
      age: age,
      gender: gender,
      village: village,
      phone: phone,
      bloodGroup: bloodGroup,
      medicalHistory: history,
      allergies: allergies,
      consentGiven: consent,
      createdAtMs: _now(),
    );
    await _persist();
  }

  @override
  Stream<List<ClinicalCase>> observeCases(String userId) =>
      _reactive(() => _cases.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> addCase({
    required String ownerId,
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
  }) async {
    final id = _makeId('case');
    final now = _now();
    final code = 'CASE-${(1000 + (now % 8999))}';
    _cases[id] = ClinicalCase(
      id: id,
      ownerId: ownerId,
      participantIds: [ownerId, if (assignedDoctorId.isNotEmpty) assignedDoctorId],
      caseCode: code,
      patientName: patientName,
      symptoms: symptoms,
      symptomDuration: duration,
      priority: priority.wireName,
      status: CaseStatus.open.wireName,
      clinicLocation: clinicLocation,
      assignedDoctorId: assignedDoctorId,
      assignedDoctorName: assignedDoctorName,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      heartRate: heartRate,
      temperatureC: temperatureC,
      spo2: spo2,
      createdAtMs: now,
      updatedAtMs: now,
    );
    await _persist();
  }

  @override
  Future<void> updateCaseNotes(
    String caseId,
    CaseStatus status,
    String notes,
    String prescriptions,
  ) async {
    final c = _cases[caseId];
    if (c != null) {
      _cases[caseId] = c.copyWith(
        status: status.wireName,
        notes: notes,
        prescriptions: prescriptions,
        updatedAtMs: _now(),
      );
      await _persist();
    }
  }

  // ---------------- PAYMENTS ----------------

  @override
  Stream<List<PaymentRecord>> observePayments(String userId) =>
      _reactive(() => _payments.values
          .where((p) => p.participantIds.contains(userId))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<PaymentRecord> recordPayment({
    required String payerId,
    required String payerName,
    required String providerId,
    required String providerName,
    String? institutionId,
    Consultation? consultation,
    required String serviceType,
    required String serviceName,
    required int amountNgn,
    required PaymentMethod paymentMethod,
    required String insuranceRef,
    required String note,
  }) async {
    final id = _makeId('pay');
    final now = _now();
    final ref = 'RCP-${_uuid.v4().substring(0, 8).toUpperCase()}';
    final record = PaymentRecord(
      id: id,
      participantIds: {payerId, providerId}.toList(),
      payerId: payerId,
      payerName: payerName,
      providerId: providerId,
      providerName: providerName,
      institutionId: institutionId,
      consultationId: consultation?.id,
      paymentReference: ref,
      serviceType: serviceType,
      serviceName: serviceName,
      amountNgn: amountNgn,
      paymentMethod: paymentMethod.wireName,
      insuranceRef: insuranceRef,
      status: 'PAID',
      note: note,
      createdAtMs: now,
    );
    _payments[id] = record;

    // Auto-credit provider wallet
    if (providerId.isNotEmpty && amountNgn > 0) {
      final w = _wallets[providerId] ??
          WalletAccount(
            id: providerId,
            userId: providerId,
            ownerName: providerName,
          );
      _wallets[providerId] = w.copyWith(
        balanceNgn: w.balanceNgn + amountNgn,
        totalEarnedNgn: w.totalEarnedNgn + amountNgn,
      );
    }

    if (consultation != null) {
      final c = _consultations[consultation.id] ?? consultation;
      _consultations[consultation.id] = c.copyWith(paymentStatus: 'PAID');
      await sendMessage(
        consultation: c,
        senderId: payerId,
        senderName: payerName,
        senderRole: CareRole.patient,
        body: 'Payment receipt $ref • $serviceName (${formatNgn(amountNgn)})',
        messageType: MessageType.paymentReceipt,
      );
    }

    _addLocalNotification(
      recipientId: payerId,
      title: 'Payment Receipt Recorded',
      body: '$serviceName (${formatNgn(amountNgn)}) • Ref $ref',
      category: 'PAYMENT',
    );
    await _persist();
    return record;
  }

  // ---------------- COMPLAINTS & NOTIFICATIONS ----------------

  @override
  Stream<List<ComplaintTicket>> observeComplaints(String userId) =>
      _reactive(() => _complaints.values
          .where((t) => t.reporterId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> addComplaint({
    required String reporterId,
    required String reporterName,
    required String facilityName,
    required ComplaintCategory category,
    required CasePriority severity,
    required String title,
    required String description,
  }) async {
    final id = _makeId('cmp');
    final now = _now();
    _complaints[id] = ComplaintTicket(
      id: id,
      reporterId: reporterId,
      reporterName: reporterName,
      ticketCode: 'TKT-${1000 + (now % 8999)}',
      facilityName: facilityName,
      category: category.wireName,
      severity: severity.wireName,
      title: title,
      description: description,
      status: ComplaintStatus.open.wireName,
      createdAtMs: now,
    );
    await _persist();
  }

  @override
  Stream<List<NotificationItem>> observeNotifications(String userId) =>
      _reactive(() => _notifications.values
          .where((n) => n.recipientId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> markNotificationRead(String id) async {
    final n = _notifications[id];
    if (n != null) {
      _notifications[id] = n.copyWith(readFlag: true);
      await _persist();
    }
  }

  void _addLocalNotification({
    required String recipientId,
    required String title,
    required String body,
    String category = 'SYSTEM',
  }) {
    final id = _makeId('notif');
    _notifications[id] = NotificationItem(
      id: id,
      recipientId: recipientId,
      title: title,
      body: body,
      category: category,
      readFlag: false,
      createdAtMs: _now(),
    );
  }

  // ---------------- SUBSCRIPTIONS ----------------

  @override
  Stream<List<SubscriptionRecord>> observeMySubscriptions(String userId) =>
      _reactive(() => _subscriptions.values
          .where((s) => s.userId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> activateSubscription({
    required String userId,
    required String userName,
    required SubscriptionPlan plan,
    required String paystackRef,
    required String paymentMode,
    required int currentExpiryMs,
  }) async {
    final now = _now();
    final startMs = currentExpiryMs > now ? currentExpiryMs : now;
    final expiresAtMs = startMs + plan.durationDays * 86400 * 1000;
    final id = _makeId('sub');
    _subscriptions[id] = SubscriptionRecord(
      id: id,
      userId: userId,
      userName: userName,
      planId: plan.wireName,
      planLabel: plan.label,
      durationDays: plan.durationDays,
      amountNgn: plan.amountNgn,
      paystackRef: paystackRef,
      paymentMode: paymentMode,
      status: 'ACTIVE',
      startsAtMs: startMs,
      expiresAtMs: expiresAtMs,
      createdAtMs: now,
    );
    final profile = _users[userId];
    if (profile != null) {
      _users[userId] = profile.copyWith(
        subscriptionPlan: plan.wireName,
        subscriptionExpiresAtMs: expiresAtMs,
        updatedAtMs: now,
      );
    }
    _addLocalNotification(
      recipientId: userId,
      title: 'Consultation Pass Activated',
      body: '${plan.label} active until ${formatExpiryDate(expiresAtMs)}.',
      category: 'SUBSCRIPTION',
    );
    await _persist();
  }

  // ---------------- WALLET & WITHDRAWALS ----------------

  @override
  Stream<WalletAccount?> observeWallet(String userId) =>
      _reactive(() => _wallets[userId]);

  @override
  Future<void> ensureWalletAndSyncBank({
    required String userId,
    required String ownerName,
    required CareRole ownerRole,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final w = _wallets[userId] ??
        WalletAccount(
          id: userId,
          userId: userId,
          ownerName: ownerName,
          ownerRole: ownerRole.wireName,
        );
    _wallets[userId] = w.copyWith(
      bankName: bankName.isNotEmpty ? bankName : w.bankName,
      accountNumber: accountNumber.isNotEmpty ? accountNumber : w.accountNumber,
      accountName: accountName.isNotEmpty ? accountName : w.accountName,
    );
    await _persist();
  }

  @override
  Future<void> saveBankDetails({
    required String userId,
    required String ownerName,
    required CareRole ownerRole,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final u = _users[userId];
    if (u != null) {
      _users[userId] = u.copyWith(
        bankName: bankName.trim(),
        accountNumber: accountNumber.trim(),
        accountName: accountName.trim(),
      );
    }
    await ensureWalletAndSyncBank(
      userId: userId,
      ownerName: ownerName,
      ownerRole: ownerRole,
      bankName: bankName.trim(),
      accountNumber: accountNumber.trim(),
      accountName: accountName.trim(),
    );
  }

  @override
  Stream<List<WithdrawalRequest>> observeMyWithdrawals(String userId) =>
      _reactive(() => _withdrawals.values
          .where((w) => w.userId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<WithdrawalRequest> requestWithdrawal({
    required String userId,
    required String userName,
    required CareRole userRole,
    required int amountNgn,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    final w = _wallets[userId];
    if (w == null || w.balanceNgn < amountNgn) {
      throw Exception('Insufficient wallet balance.');
    }
    final id = _makeId('wdr');
    final now = _now();
    final req = WithdrawalRequest(
      id: id,
      userId: userId,
      userName: userName,
      userRole: userRole.wireName,
      amountNgn: amountNgn,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
      reference: 'WDR-${_uuid.v4().substring(0, 6).toUpperCase()}',
      status: WithdrawalStatus.pending.wireName,
      createdAtMs: now,
    );
    _withdrawals[id] = req;
    _wallets[userId] = w.copyWith(
      balanceNgn: w.balanceNgn - amountNgn,
      pendingWithdrawalNgn: w.pendingWithdrawalNgn + amountNgn,
    );
    await _persist();
    return req;
  }

  // ---------------- VERIFICATION DOCS ----------------

  @override
  Stream<List<VerificationDoc>> observeMyVerificationDocs(String userId) =>
      _reactive(() => _verificationDocs.values
          .where((d) => d.userId == userId)
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> uploadVerificationDoc({
    required String userId,
    required String userName,
    required CareRole userRole,
    required VerificationDocType docType,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String base64Data,
  }) async {
    final id = _makeId('vdoc');
    _verificationDocs[id] = VerificationDoc(
      id: id,
      userId: userId,
      userName: userName,
      userRole: userRole.wireName,
      docType: docType.wireName,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      base64Data: base64Data,
      status: 'PENDING',
      createdAtMs: _now(),
    );
    final count = _verificationDocs.values.where((d) => d.userId == userId).length;
    if (_users.containsKey(userId)) {
      _users[userId] = _users[userId]!.copyWith(verificationDocCount: count);
    }
    if (_directory.containsKey(userId)) {
      _directory[userId] =
          _directory[userId]!.copyWith(verificationDocCount: count);
    }
    await _persist();
  }

  @override
  Future<void> deleteVerificationDoc(String userId, String docId) async {
    _verificationDocs.remove(docId);
    final count = _verificationDocs.values.where((d) => d.userId == userId).length;
    if (_users.containsKey(userId)) {
      _users[userId] = _users[userId]!.copyWith(verificationDocCount: count);
    }
    await _persist();
  }

  // ---------------- ADMIN ----------------

  @override
  Stream<List<UserProfile>> observeAllUsersAdmin() =>
      _reactive(() => _users.values.toList());

  @override
  Stream<List<WithdrawalRequest>> observeAllWithdrawalsAdmin() =>
      _reactive(() => _withdrawals.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<VerificationDoc>> observeAllVerificationDocsAdmin() =>
      _reactive(() => _verificationDocs.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<PaymentRecord>> observeAllPaymentsAdmin() =>
      _reactive(() => _payments.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<SubscriptionRecord>> observeAllSubscriptionsAdmin() =>
      _reactive(() => _subscriptions.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<ComplaintTicket>> observeAllComplaintsAdmin() =>
      _reactive(() => _complaints.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<EmergencyAlert>> observeAllEmergenciesAdmin() =>
      _reactive(() => _emergencies.values.toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<Consultation>> observeAllConsultationsAdmin() =>
      _reactive(() => _consultations.values.toList()
        ..sort((a, b) => (b.updatedAtMs ?? 0).compareTo(a.updatedAtMs ?? 0)));

  @override
  Future<void> adminUpdatePractitionerStatus(
    String userId,
    String approvalStatus,
    String licenceStatus,
  ) async {
    final now = _now();
    if (_users.containsKey(userId)) {
      _users[userId] = _users[userId]!.copyWith(
        approvalStatus: approvalStatus,
        licenceStatus: licenceStatus,
        updatedAtMs: now,
      );
    }
    if (_directory.containsKey(userId)) {
      _directory[userId] = _directory[userId]!.copyWith(
        approvalStatus: approvalStatus,
        licenceStatus: licenceStatus,
        updatedAtMs: now,
      );
    }
    await _persist();
  }

  @override
  Future<void> adminReviewVerificationDoc(String docId, String status) async {
    final d = _verificationDocs[docId];
    if (d != null) {
      _verificationDocs[docId] = d.copyWith(status: status);
      await _persist();
    }
  }

  @override
  Future<void> adminRemoveUser(
    String userId, {
    bool deleteProfile = false,
  }) async {
    _directory.remove(userId);
    if (deleteProfile) {
      _users.remove(userId);
    } else if (_users.containsKey(userId)) {
      _users[userId] = _users[userId]!.copyWith(
        approvalStatus: 'REMOVED',
        available: false,
        updatedAtMs: _now(),
      );
    }
    await _persist();
  }

  @override
  Future<void> adminDeleteInstitution(String institutionId) async {
    _institutions.remove(institutionId);
    await _persist();
  }

  @override
  Future<void> adminRespondToComplaint(
    ComplaintTicket ticket,
    ComplaintStatus status,
    String replyText,
  ) async {
    _complaints[ticket.id] = ticket.copyWith(
      status: status.wireName,
      responseText: replyText,
    );
    _addLocalNotification(
      recipientId: ticket.reporterId,
      title: 'Admin Reply: ${ticket.title}',
      body: replyText,
      category: 'COMPLAINT',
    );
    await _persist();
  }

  @override
  Future<void> adminProcessWithdrawal(
    WithdrawalRequest request,
    WithdrawalStatus targetStatus,
    String adminNote,
    String processedBy,
  ) async {
    _withdrawals[request.id] = request.copyWith(
      status: targetStatus.wireName,
      adminNote: adminNote,
      processedBy: processedBy,
    );
    final w = _wallets[request.userId];
    if (w != null) {
      final newPending =
          (w.pendingWithdrawalNgn - request.amountNgn).clamp(0, 999999999);
      if (targetStatus == WithdrawalStatus.disbursed ||
          targetStatus == WithdrawalStatus.approved) {
        _wallets[request.userId] = w.copyWith(
          pendingWithdrawalNgn: newPending,
          totalWithdrawnNgn: w.totalWithdrawnNgn + request.amountNgn,
        );
      } else if (targetStatus == WithdrawalStatus.rejected) {
        _wallets[request.userId] = w.copyWith(
          pendingWithdrawalNgn: newPending,
          balanceNgn: w.balanceNgn + request.amountNgn,
        );
      }
    }
    await _persist();
  }
}
