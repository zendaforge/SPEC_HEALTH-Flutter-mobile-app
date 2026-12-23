import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';
import 'spec_crypto.dart';
import 'spec_models.dart';
import 'spec_repository.dart';

/// Production Firestore implementation matching all 17 collections from the
/// original SPEC_HEALTH Android app (`ai-studio-android-specheal-4d5241d7-8013-476d-8d84-0af3cbbeb40b`).
class FirestoreSpecRepository implements SpecRepository {
  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  FirestoreSpecRepository({FirebaseFirestore? db})
      : _db = db ??
            FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: kFirestoreDatabaseId,
            );

  @override
  bool get isLiveFirebase => true;

  String _makeId(String prefix) =>
      '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4().substring(0, 6)}';

  // ---------------- PROFILE & DIRECTORY ----------------

  @override
  Stream<UserProfile?> observeProfile(String userId) => _db
      .collection('users')
      .doc(userId)
      .snapshots()
      .map((s) => s.exists ? UserProfile.fromMap(s.data()!, id: s.id) : null);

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
    final safeRole = role == CareRole.admin ? CareRole.patient : role;
    final safeName =
        displayName.trim().isEmpty ? 'SPEC_HEALTH Member' : displayName.trim();
    final licenceStatus = safeRole.isPractitioner && licenseNumber.isNotEmpty
        ? 'PENDING'
        : 'NOT_APPLICABLE';
    final docRef = _db.collection('users').doc(userId);
    final dirRef = _db.collection('directory').doc(userId);
    final existingUser = await docRef.get();
    final existingDir = await dirRef.get();

    final userMap = <String, dynamic>{
      'displayName': safeName,
      'email': email.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'address': address.trim(),
      'clinicName': clinicName.trim(),
      'careRole': safeRole.wireName,
      'specialty': specialty.trim(),
      'licenseNumber': licenseNumber.trim(),
      'consultationFeeNgn': consultationFeeNgn.clamp(0, 50000000),
      'available': available,
      'latitude': ?latitude,
      'longitude': ?longitude,
      'bankName': bankName.trim(),
      'accountNumber': accountNumber.trim(),
      'accountName': accountName.trim(),
      if (photoBase64 != null && photoBase64.isNotEmpty)
        'photoBase64': photoBase64,
      'roleConfirmed': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (existingUser.exists) {
      await docRef.update(userMap);
    } else {
      await docRef.set({
        ...userMap,
        'userId': userId,
        'approvalStatus': 'APPROVED',
        'licenceStatus': licenceStatus,
        'activePlan': 'STANDARD',
        'subscriptionPlan': '',
        'subscriptionExpiresAtMs': 0,
        'verificationDocCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final dirMap = <String, dynamic>{
      'displayName': safeName,
      'careRole': safeRole.wireName,
      'specialty': specialty.trim(),
      'clinicName': clinicName.trim(),
      'city': city.trim(),
      if (safeRole.isPractitioner) 'contactPhone': phone.trim(),
      'licenseNumber': licenseNumber.trim(),
      'consultationFeeNgn': consultationFeeNgn.clamp(0, 50000000),
      'available': available,
      'latitude': ?latitude,
      'longitude': ?longitude,
      if (photoBase64 != null && photoBase64.isNotEmpty)
        'photoBase64': photoBase64,
      'bio': bio.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (existingDir.exists) {
      await dirRef.update(dirMap);
    } else {
      await dirRef.set({
        ...dirMap,
        'userId': userId,
        'licenceStatus': licenceStatus,
        'approvalStatus': 'APPROVED',
        'verificationDocCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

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
  }

  @override
  Future<void> toggleAvailability(String userId, bool available) async {
    await _db.collection('users').doc(userId).update({
      'available': available,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    try {
      await _db.collection('directory').doc(userId).update({
        'available': available,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  @override
  Future<void> updateMyLocation(
    String userId,
    String city,
    double lat,
    double lng,
  ) async {
    final patch = {
      'city': city.trim().isEmpty ? 'Detected Location' : city.trim(),
      'latitude': lat.clamp(-90.0, 90.0),
      'longitude': lng.clamp(-180.0, 180.0),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _db.collection('users').doc(userId).update(patch);
    try {
      await _db.collection('directory').doc(userId).update(patch);
    } catch (_) {}
  }

  @override
  Stream<List<DirectoryEntry>> observeDirectory(String userId) => _db
      .collection('directory')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => DirectoryEntry.fromMap(d.data(), id: d.id))
          .toList());

  // ---------------- INSTITUTIONS ----------------

  @override
  Stream<List<Institution>> observeInstitutions(String userId) => _db
      .collection('institutions')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Institution.fromMap(d.data(), id: d.id))
          .toList());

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
    await _db.collection('institutions').doc(id).set({
      'ownerId': ownerId,
      'name': name.trim(),
      'institutionType': type.wireName,
      'licenseNumber': licenseNumber.trim(),
      'hotline': hotline.trim(),
      'emergencyHotline': emergencyHotline.trim(),
      'city': city.trim(),
      'address': address.trim(),
      'operatingHours':
          operatingHours.trim().isEmpty ? '24/7' : operatingHours.trim(),
      'servicesSummary': servicesSummary.trim(),
      'capacityNote': capacityNote.trim(),
      'acceptingEmergency': acceptingEmergency,
      'consultationFeeNgn': consultationFeeNgn,
      'verificationStatus': 'REGISTERED',
      'latitude': ?latitude,
      'longitude': ?longitude,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> verifyInstitution(String institutionId, String status) async {
    await _db.collection('institutions').doc(institutionId).update({
      'verificationStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- EMERGENCY ----------------

  @override
  Stream<EmergencyProfile?> observeEmergencyProfile(String userId) => _db
      .collection('emergency_profiles')
      .doc(userId)
      .snapshots()
      .map((s) =>
          s.exists ? EmergencyProfile.fromMap(s.data()!, id: s.id) : null);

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
    await _db.collection('emergency_profiles').doc(userId).set({
      'userId': userId,
      'fullName': fullName.trim(),
      'bloodGroup': bloodGroup,
      'genotype': genotype.trim(),
      'allergies': allergies.trim(),
      'chronicConditions': chronicConditions.trim(),
      'currentMedications': currentMedications.trim(),
      'emergencyContactName': emergencyContactName.trim(),
      'emergencyContactPhone': emergencyContactPhone.trim(),
      'preferredHospital': preferredHospital.trim(),
      'medicalNotes': medicalNotes.trim(),
      'organDonor': organDonor,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Stream<List<EmergencyAlert>> observeActiveEmergencies(String userId) => _db
      .collection('emergencies')
      .where('status', whereIn: ['ACTIVE', 'RESPONDING'])
      .snapshots()
      .map((s) => s.docs
          .map((d) => EmergencyAlert.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<EmergencyAlert>> observeMyEmergencies(String userId) => _db
      .collection('emergencies')
      .where('requesterId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => EmergencyAlert.fromMap(d.data(), id: d.id))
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
    await _db.collection('emergencies').doc(id).set({
      'requesterId': requesterId,
      'requesterName': requesterName,
      'category': category.wireName,
      'severity': severity.wireName,
      'status': EmergencyStatus.active.wireName,
      'description': description.trim(),
      'contactPhone': contactPhone.trim(),
      'city': city.trim(),
      'bloodGroup': bloodGroup,
      'allergies': allergies,
      'latitude': ?latitude,
      'longitude': ?longitude,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> respondToEmergency(
    EmergencyAlert alert,
    String responderId,
    String responderName,
    CareRole responderRole,
  ) async {
    await _db.collection('emergencies').doc(alert.id).update({
      'status': EmergencyStatus.responding.wireName,
      'responderId': responderId,
      'responderName': responderName,
      'responderRole': responderRole.wireName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateEmergencyStatus(
    String alertId,
    EmergencyStatus status,
  ) async {
    await _db.collection('emergencies').doc(alertId).update({
      'status': status.wireName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- CONSULTATIONS & MESSAGES ----------------

  @override
  Stream<List<Consultation>> observeConsultations(String userId) => _db
      .collection('consultations')
      .where('participantIds', arrayContains: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => Consultation.fromMap(d.data(), id: d.id))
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
    final existing = await _db
        .collection('consultations')
        .where('participantIds', arrayContains: myUid)
        .get();
    for (final doc in existing.docs) {
      final c = Consultation.fromMap(doc.data(), id: doc.id);
      if (c.participantIds.contains(peerUid)) return c;
    }
    final id = _makeId('cns');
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
          : 'Encrypted consultation started',
      feeNgn: feeNgn,
      paymentStatus: 'UNPAID',
    );
    await _db.collection('consultations').doc(id).set({
      'participantIds': room.participantIds,
      'patientId': myUid,
      'patientName': myName,
      'doctorId': peerUid,
      'doctorName': peerName,
      'doctorRole': peerRole.wireName,
      'specialty': specialty,
      'consultationReference': ref,
      'subject': room.subject,
      'status': room.status,
      'lastMessage': room.lastMessage,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'callDurationSec': 0,
      'feeNgn': feeNgn,
      'paymentStatus': 'UNPAID',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return room;
  }

  @override
  Stream<List<ConsultationMessage>> observeMessages(
    String userId,
    Consultation consultation,
  ) =>
      _db
          .collection('consultations')
          .doc(consultation.id)
          .collection('messages')
          .orderBy('createdAt')
          .snapshots()
          .asyncMap((snap) async {
        final out = <ConsultationMessage>[];
        for (final doc in snap.docs) {
          final m = ConsultationMessage.fromMap(doc.data(), id: doc.id);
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
        return out;
      });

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
    final encrypted = await SpecCrypto.encrypt(
      plaintext: body,
      consultationId: consultation.id,
      patientId: consultation.patientId,
      doctorId: consultation.doctorId,
    );
    final id = _makeId('msg');
    await _db
        .collection('consultations')
        .doc(consultation.id)
        .collection('messages')
        .doc(id)
        .set({
      'participantIds': consultation.participantIds,
      'senderId': senderId,
      'senderRole': senderRole.wireName,
      'senderName': senderName,
      'body': encrypted,
      'messageType': messageType.wireName,
      'encrypted': true,
      'callType': ?callType,
      'callStatus': ?callStatus,
      'callDurationSec': ?callDurationSec,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('consultations').doc(consultation.id).update({
      'lastMessage': body.length > 90 ? body.substring(0, 90) : body,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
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
    final id = _makeId('msg');
    final label = messageType == MessageType.voiceNote
        ? 'Voice note (${formatDuration(audioDurationSec ?? 0)})'
        : 'File: $fileName';
    await _db
        .collection('consultations')
        .doc(consultation.id)
        .collection('messages')
        .doc(id)
        .set({
      'participantIds': consultation.participantIds,
      'senderId': senderId,
      'senderRole': senderRole.wireName,
      'senderName': senderName,
      'body': label,
      'messageType': messageType.wireName,
      'encrypted': false,
      'attachmentName': fileName,
      'attachmentMimeType': mimeType,
      'attachmentSizeBytes': sizeBytes,
      'attachmentBase64': base64Data,
      'audioDurationSec': ?audioDurationSec,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('consultations').doc(consultation.id).update({
      'lastMessage': label,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- CALL SIGNALS ----------------

  @override
  Stream<CallSignal> observeIncomingCallSignals(String userId) => _db
      .collection('call_signals')
      .where('recipientId', isEqualTo: userId)
      .snapshots()
      .expand((snap) => snap.docChanges
          .where((c) => c.type == DocumentChangeType.added)
          .map((c) => CallSignal.fromMap(c.doc.data() ?? {}, id: c.doc.id)));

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
    final id = _makeId('sig');
    await _db.collection('call_signals').doc(id).set({
      'signalId': id,
      'consultationId': consultationId,
      'senderId': senderId,
      'recipientId': recipientId,
      'type': type,
      'callType': callType,
      'callerName': callerName,
      'payloadJson': payloadJson,
      'createdAtMs': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> deleteCallSignalQuietly(String signalId) async {
    try {
      await _db.collection('call_signals').doc(signalId).delete();
    } catch (_) {}
  }

  // ---------------- PATIENTS & CASES ----------------

  @override
  Stream<List<PatientRecord>> observePatients(String userId) => _db
      .collection('patients')
      .where('ownerId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => PatientRecord.fromMap(d.data(), id: d.id))
          .toList()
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
    await _db.collection('patients').doc(id).set({
      'ownerId': ownerId,
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'village': village,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'medicalHistory': history,
      'allergies': allergies,
      'consentGiven': consent,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<List<ClinicalCase>> observeCases(String userId) => _db
      .collection('clinical_cases')
      .where('participantIds', arrayContains: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => ClinicalCase.fromMap(d.data(), id: d.id))
          .toList()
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
    final code = 'CASE-${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}';
    await _db.collection('clinical_cases').doc(id).set({
      'ownerId': ownerId,
      'participantIds': [
        ownerId,
        if (assignedDoctorId.isNotEmpty) assignedDoctorId,
      ],
      'caseCode': code,
      'patientName': patientName,
      'symptoms': symptoms,
      'symptomDuration': duration,
      'priority': priority.wireName,
      'status': CaseStatus.open.wireName,
      'clinicLocation': clinicLocation,
      'assignedDoctorId': assignedDoctorId,
      'assignedDoctorName': assignedDoctorName,
      'systolicBp': ?systolicBp,
      'diastolicBp': ?diastolicBp,
      'heartRate': ?heartRate,
      'temperatureC': ?temperatureC,
      'spo2': ?spo2,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateCaseNotes(
    String caseId,
    CaseStatus status,
    String notes,
    String prescriptions,
  ) async {
    await _db.collection('clinical_cases').doc(caseId).update({
      'status': status.wireName,
      'notes': notes,
      'prescriptions': prescriptions,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- PAYMENTS ----------------

  @override
  Stream<List<PaymentRecord>> observePayments(String userId) => _db
      .collection('payments')
      .where('participantIds', arrayContains: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => PaymentRecord.fromMap(d.data(), id: d.id))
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
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _db.collection('payments').doc(id).set({
      ...record.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (providerId.isNotEmpty && amountNgn > 0) {
      await _db.collection('wallets').doc(providerId).set({
        'userId': providerId,
        'ownerName': providerName,
        'balanceNgn': FieldValue.increment(amountNgn),
        'totalEarnedNgn': FieldValue.increment(amountNgn),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    if (consultation != null) {
      await _db
          .collection('consultations')
          .doc(consultation.id)
          .update({'paymentStatus': 'PAID'});
    }
    return record;
  }

  // ---------------- COMPLAINTS & NOTIFICATIONS ----------------

  @override
  Stream<List<ComplaintTicket>> observeComplaints(String userId) => _db
      .collection('complaints')
      .where('reporterId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => ComplaintTicket.fromMap(d.data(), id: d.id))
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
    await _db.collection('complaints').doc(id).set({
      'reporterId': reporterId,
      'reporterName': reporterName,
      'ticketCode': 'TKT-${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}',
      'facilityName': facilityName,
      'category': category.wireName,
      'severity': severity.wireName,
      'title': title,
      'description': description,
      'status': ComplaintStatus.open.wireName,
      'responseText': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<List<NotificationItem>> observeNotifications(String userId) => _db
      .collection('notifications')
      .where('recipientId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => NotificationItem.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Future<void> markNotificationRead(String id) async {
    await _db
        .collection('notifications')
        .doc(id)
        .update({'readFlag': true, 'updatedAt': FieldValue.serverTimestamp()});
  }

  // ---------------- SUBSCRIPTIONS ----------------

  @override
  Stream<List<SubscriptionRecord>> observeMySubscriptions(String userId) => _db
      .collection('subscriptions')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => SubscriptionRecord.fromMap(d.data(), id: d.id))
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
    final now = DateTime.now().millisecondsSinceEpoch;
    final startMs = currentExpiryMs > now ? currentExpiryMs : now;
    final expiresAtMs = startMs + plan.durationDays * 86400 * 1000;
    final id = _makeId('sub');
    await _db.collection('subscriptions').doc(id).set({
      'userId': userId,
      'userName': userName,
      'planId': plan.wireName,
      'planLabel': plan.label,
      'durationDays': plan.durationDays,
      'amountNgn': plan.amountNgn,
      'paystackRef': paystackRef,
      'paymentMode': paymentMode,
      'status': 'ACTIVE',
      'startsAtMs': startMs,
      'expiresAtMs': expiresAtMs,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _db.collection('users').doc(userId).update({
      'subscriptionPlan': plan.wireName,
      'subscriptionExpiresAtMs': expiresAtMs,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------- WALLET & WITHDRAWALS ----------------

  @override
  Stream<WalletAccount?> observeWallet(String userId) => _db
      .collection('wallets')
      .doc(userId)
      .snapshots()
      .map((s) => s.exists ? WalletAccount.fromMap(s.data()!, id: s.id) : null);

  @override
  Future<void> ensureWalletAndSyncBank({
    required String userId,
    required String ownerName,
    required CareRole ownerRole,
    required String bankName,
    required String accountNumber,
    required String accountName,
  }) async {
    await _db.collection('wallets').doc(userId).set({
      'userId': userId,
      'ownerName': ownerName,
      'ownerRole': ownerRole.wireName,
      if (bankName.isNotEmpty) 'bankName': bankName,
      if (accountNumber.isNotEmpty) 'accountNumber': accountNumber,
      if (accountName.isNotEmpty) 'accountName': accountName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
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
    await _db.collection('users').doc(userId).update({
      'bankName': bankName.trim(),
      'accountNumber': accountNumber.trim(),
      'accountName': accountName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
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
  Stream<List<WithdrawalRequest>> observeMyWithdrawals(String userId) => _db
      .collection('withdrawals')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => WithdrawalRequest.fromMap(d.data(), id: d.id))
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
    final id = _makeId('wdr');
    final ref = 'WDR-${_uuid.v4().substring(0, 6).toUpperCase()}';
    final walletRef = _db.collection('wallets').doc(userId);
    final reqRef = _db.collection('withdrawals').doc(id);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(walletRef);
      final bal = (snap.data()?['balanceNgn'] as num?)?.toInt() ?? 0;
      if (bal < amountNgn) {
        throw Exception('Insufficient wallet balance.');
      }
      tx.update(walletRef, {
        'balanceNgn': FieldValue.increment(-amountNgn),
        'pendingWithdrawalNgn': FieldValue.increment(amountNgn),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(reqRef, {
        'userId': userId,
        'userName': userName,
        'userRole': userRole.wireName,
        'amountNgn': amountNgn,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
        'reference': ref,
        'status': WithdrawalStatus.pending.wireName,
        'adminNote': '',
        'processedBy': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return WithdrawalRequest(
      id: id,
      userId: userId,
      userName: userName,
      userRole: userRole.wireName,
      amountNgn: amountNgn,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
      reference: ref,
      status: WithdrawalStatus.pending.wireName,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ---------------- VERIFICATION DOCS ----------------

  @override
  Stream<List<VerificationDoc>> observeMyVerificationDocs(String userId) => _db
      .collection('verification_docs')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs
          .map((d) => VerificationDoc.fromMap(d.data(), id: d.id))
          .toList());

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
    await _db.collection('verification_docs').doc(id).set({
      'userId': userId,
      'userName': userName,
      'userRole': userRole.wireName,
      'docType': docType.wireName,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'base64Data': base64Data,
      'status': 'PENDING',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteVerificationDoc(String userId, String docId) async {
    await _db.collection('verification_docs').doc(docId).delete();
  }

  // ---------------- ADMIN ----------------

  @override
  Stream<List<UserProfile>> observeAllUsersAdmin() => _db
      .collection('users')
      .snapshots()
      .map((s) =>
          s.docs.map((d) => UserProfile.fromMap(d.data(), id: d.id)).toList());

  @override
  Stream<List<WithdrawalRequest>> observeAllWithdrawalsAdmin() => _db
      .collection('withdrawals')
      .snapshots()
      .map((s) => s.docs
          .map((d) => WithdrawalRequest.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<VerificationDoc>> observeAllVerificationDocsAdmin() => _db
      .collection('verification_docs')
      .snapshots()
      .map((s) => s.docs
          .map((d) => VerificationDoc.fromMap(d.data(), id: d.id))
          .toList());

  @override
  Stream<List<PaymentRecord>> observeAllPaymentsAdmin() => _db
      .collection('payments')
      .snapshots()
      .map((s) => s.docs
          .map((d) => PaymentRecord.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<SubscriptionRecord>> observeAllSubscriptionsAdmin() => _db
      .collection('subscriptions')
      .snapshots()
      .map((s) => s.docs
          .map((d) => SubscriptionRecord.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<ComplaintTicket>> observeAllComplaintsAdmin() => _db
      .collection('complaints')
      .snapshots()
      .map((s) => s.docs
          .map((d) => ComplaintTicket.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<EmergencyAlert>> observeAllEmergenciesAdmin() => _db
      .collection('emergencies')
      .snapshots()
      .map((s) => s.docs
          .map((d) => EmergencyAlert.fromMap(d.data(), id: d.id))
          .toList()
        ..sort((a, b) => (b.createdAtMs ?? 0).compareTo(a.createdAtMs ?? 0)));

  @override
  Stream<List<Consultation>> observeAllConsultationsAdmin() => _db
      .collection('consultations')
      .snapshots()
      .map((s) => s.docs
          .map((d) => Consultation.fromMap(d.data(), id: d.id))
          .toList());

  @override
  Future<void> adminUpdatePractitionerStatus(
    String userId,
    String approvalStatus,
    String licenceStatus,
  ) async {
    final patch = {
      'approvalStatus': approvalStatus,
      'licenceStatus': licenceStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _db.collection('users').doc(userId).update(patch);
    try {
      await _db.collection('directory').doc(userId).update(patch);
    } catch (_) {}
  }

  @override
  Future<void> adminReviewVerificationDoc(String docId, String status) async {
    await _db
        .collection('verification_docs')
        .doc(docId)
        .update({'status': status});
  }

  @override
  Future<void> adminRemoveUser(
    String userId, {
    bool deleteProfile = false,
  }) async {
    try {
      await _db.collection('directory').doc(userId).delete();
    } catch (_) {}
    if (deleteProfile) {
      await _db.collection('users').doc(userId).delete();
    } else {
      await _db.collection('users').doc(userId).update({
        'approvalStatus': 'REMOVED',
        'available': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Future<void> adminDeleteInstitution(String institutionId) async {
    await _db.collection('institutions').doc(institutionId).delete();
  }

  @override
  Future<void> adminRespondToComplaint(
    ComplaintTicket ticket,
    ComplaintStatus status,
    String replyText,
  ) async {
    await _db.collection('complaints').doc(ticket.id).update({
      'status': status.wireName,
      'responseText': replyText,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> adminProcessWithdrawal(
    WithdrawalRequest request,
    WithdrawalStatus targetStatus,
    String adminNote,
    String processedBy,
  ) async {
    final wdrRef = _db.collection('withdrawals').doc(request.id);
    final walletRef = _db.collection('wallets').doc(request.userId);
    await _db.runTransaction((tx) async {
      tx.update(wdrRef, {
        'status': targetStatus.wireName,
        'adminNote': adminNote,
        'processedBy': processedBy,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (targetStatus == WithdrawalStatus.disbursed ||
          targetStatus == WithdrawalStatus.approved) {
        tx.update(walletRef, {
          'pendingWithdrawalNgn': FieldValue.increment(-request.amountNgn),
          'totalWithdrawnNgn': FieldValue.increment(request.amountNgn),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else if (targetStatus == WithdrawalStatus.rejected) {
        tx.update(walletRef, {
          'pendingWithdrawalNgn': FieldValue.increment(-request.amountNgn),
          'balanceNgn': FieldValue.increment(request.amountNgn),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}
