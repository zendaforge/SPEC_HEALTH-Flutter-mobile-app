import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/spec_models.dart';
import '../data/spec_repository.dart';

class ActiveCallSession {
  final Consultation consultation;
  final String peerUid;
  final String peerName;
  final CallMode mode;
  final bool isCaller;
  final String? remoteOfferJson;

  const ActiveCallSession({
    required this.consultation,
    required this.peerUid,
    required this.peerName,
    required this.mode,
    required this.isCaller,
    this.remoteOfferJson,
  });
}

class SpecViewModel extends ChangeNotifier {
  final SpecRepository repository;
  final String currentUserId;
  final String initialDisplayName;
  final String initialEmail;
  final void Function(String message)? onToast;

  UserProfile? profile;
  bool profileLoaded = false;
  List<DirectoryEntry> directory = [];
  List<Institution> institutions = [];
  EmergencyProfile? emergencyProfile;
  List<EmergencyAlert> activeEmergencies = [];
  List<EmergencyAlert> myEmergencies = [];
  List<Consultation> consultations = [];
  List<PatientRecord> patients = [];
  List<ClinicalCase> cases = [];
  List<PaymentRecord> payments = [];
  List<ComplaintTicket> complaints = [];
  List<NotificationItem> notifications = [];
  List<SubscriptionRecord> subscriptions = [];
  WalletAccount? wallet;
  List<WithdrawalRequest> withdrawals = [];
  List<VerificationDoc> verificationDocs = [];
  List<ConsultationMessage> messages = [];
  bool messagesLoading = false;

  // Admin collections
  List<UserProfile> adminUsers = [];
  List<WithdrawalRequest> adminWithdrawals = [];
  List<VerificationDoc> adminDocs = [];
  List<PaymentRecord> adminPayments = [];
  List<SubscriptionRecord> adminSubscriptions = [];
  List<ComplaintTicket> adminComplaints = [];
  List<EmergencyAlert> adminEmergencies = [];
  List<Consultation> adminConsultations = [];
  bool _adminStreamsStarted = false;

  IncomingCall? incomingCall;
  ActiveCallSession? activeCall;
  final StreamController<CallSignal> _callSignalsController =
      StreamController<CallSignal>.broadcast();
  Stream<CallSignal> get callSignals => _callSignalsController.stream;

  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<List<ConsultationMessage>>? _messageSub;
  String? _observedRoomId;
  final Map<String, List<CallSignal>> _pendingIncomingIce = {};

  SpecViewModel({
    required this.repository,
    required this.currentUserId,
    required this.initialDisplayName,
    required this.initialEmail,
    this.onToast,
  }) {
    _startStreams();
  }

  CareRole get currentRole => CareRole.fromRaw(profile?.careRole);

  String get myDisplayName =>
      (profile?.displayName.isNotEmpty == true)
          ? profile!.displayName
          : (initialDisplayName.isNotEmpty
              ? initialDisplayName
              : 'SPEC_HEALTH Member');

  double? get myLat => profile?.latitude;
  double? get myLng => profile?.longitude;

  bool get isAdmin =>
      profile?.careRole.toUpperCase() == CareRole.admin.wireName ||
      kAdminEmails.contains(initialEmail.toLowerCase());

  bool get hasActiveSubscription => isSubscriptionActive(profile);

  int get unreadNotifCount => notifications.where((n) => !n.readFlag).length;

  void emitMessage(String text) => onToast?.call(text);

  void _startStreams() {
    _subs.add(repository.observeProfile(currentUserId).listen((v) {
      profile = v;
      profileLoaded = true;
      notifyListeners();
    }));
    _subs.add(repository.observeDirectory(currentUserId).listen((v) {
      directory = v;
      notifyListeners();
    }));
    _subs.add(repository.observeInstitutions(currentUserId).listen((v) {
      institutions = v;
      notifyListeners();
    }));
    _subs.add(repository.observeEmergencyProfile(currentUserId).listen((v) {
      emergencyProfile = v;
      notifyListeners();
    }));
    _subs.add(repository.observeActiveEmergencies(currentUserId).listen((v) {
      activeEmergencies = v;
      notifyListeners();
    }));
    _subs.add(repository.observeMyEmergencies(currentUserId).listen((v) {
      myEmergencies = v;
      notifyListeners();
    }));
    _subs.add(repository.observeConsultations(currentUserId).listen((v) {
      consultations = v;
      notifyListeners();
    }));
    _subs.add(repository.observePatients(currentUserId).listen((v) {
      patients = v;
      notifyListeners();
    }));
    _subs.add(repository.observeCases(currentUserId).listen((v) {
      cases = v;
      notifyListeners();
    }));
    _subs.add(repository.observePayments(currentUserId).listen((v) {
      payments = v;
      notifyListeners();
    }));
    _subs.add(repository.observeComplaints(currentUserId).listen((v) {
      complaints = v;
      notifyListeners();
    }));
    _subs.add(repository.observeNotifications(currentUserId).listen((v) {
      notifications = v;
      notifyListeners();
    }));
    _subs.add(repository.observeMySubscriptions(currentUserId).listen((v) {
      subscriptions = v;
      notifyListeners();
    }));
    _subs.add(repository.observeWallet(currentUserId).listen((v) {
      wallet = v;
      notifyListeners();
    }));
    _subs.add(repository.observeMyWithdrawals(currentUserId).listen((v) {
      withdrawals = v;
      notifyListeners();
    }));
    _subs.add(repository.observeMyVerificationDocs(currentUserId).listen((v) {
      verificationDocs = v;
      notifyListeners();
    }));
    _subs.add(repository.observeIncomingCallSignals(currentUserId).listen((sig) {
      if (sig.type == 'call:offer' && activeCall == null) {
        incomingCall = IncomingCall(
          signalId: sig.signalId,
          consultationId: sig.consultationId,
          fromUid: sig.senderId,
          callerName: sig.callerName.isNotEmpty
              ? sig.callerName
              : 'SPEC_HEALTH Caller',
          callType: sig.callType,
          offerJson: sig.payloadJson,
        );
        notifyListeners();
        repository.publishCallSignal(
          consultationId: sig.consultationId,
          senderId: currentUserId,
          recipientId: sig.senderId,
          type: 'call:ringing',
          callType: sig.callType,
          callerName: myDisplayName,
          payloadJson: '{}',
        );
      } else if (sig.type == 'call:ice-candidate' && activeCall == null) {
        final list = _pendingIncomingIce.putIfAbsent(sig.consultationId, () => []);
        if (list.length < 120) list.add(sig);
      } else {
        _callSignalsController.add(sig);
      }
      repository.deleteCallSignalQuietly(sig.signalId);
    }));
  }

  void startAdminStreams() {
    if (_adminStreamsStarted) return;
    _adminStreamsStarted = true;
    _subs.add(repository.observeAllUsersAdmin().listen((v) {
      adminUsers = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllWithdrawalsAdmin().listen((v) {
      adminWithdrawals = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllVerificationDocsAdmin().listen((v) {
      adminDocs = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllPaymentsAdmin().listen((v) {
      adminPayments = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllSubscriptionsAdmin().listen((v) {
      adminSubscriptions = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllComplaintsAdmin().listen((v) {
      adminComplaints = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllEmergenciesAdmin().listen((v) {
      adminEmergencies = v;
      notifyListeners();
    }));
    _subs.add(repository.observeAllConsultationsAdmin().listen((v) {
      adminConsultations = v;
      notifyListeners();
    }));
  }

  // ---------------- ACTIONS ----------------

  Future<bool> saveProfile({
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
    String bio = '',
    String bankName = '',
    String accountNumber = '',
    String accountName = '',
    String? photoBase64,
  }) async {
    try {
      await repository.saveProfileAndDirectory(
        userId: currentUserId,
        displayName: displayName,
        email: initialEmail,
        phone: phone,
        city: city,
        address: address,
        clinicName: clinicName,
        role: role,
        specialty: specialty,
        licenseNumber: licenseNumber,
        consultationFeeNgn: consultationFeeNgn,
        available: available,
        latitude: latitude,
        longitude: longitude,
        bio: bio,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
        photoBase64: photoBase64,
      );
      emitMessage('Profile saved.');
      return true;
    } catch (e) {
      emitMessage(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  Future<void> toggleAvailability(bool next) async {
    try {
      await repository.toggleAvailability(currentUserId, next);
      emitMessage(next
          ? 'You are now visible & available nearby.'
          : 'Availability paused.');
    } catch (e) {
      emitMessage('Could not update availability.');
    }
  }

  Future<void> updateLocation(String city, double lat, double lng) async {
    try {
      await repository.updateMyLocation(currentUserId, city, lat, lng);
      emitMessage('Location updated to $city for nearby matching.');
    } catch (e) {
      emitMessage('Failed to update location.');
    }
  }

  Future<bool> registerInstitution({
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
    try {
      await repository.registerInstitution(
        ownerId: currentUserId,
        name: name,
        type: type,
        licenseNumber: licenseNumber,
        hotline: hotline,
        emergencyHotline: emergencyHotline,
        city: city,
        address: address,
        operatingHours: operatingHours,
        servicesSummary: servicesSummary,
        capacityNote: capacityNote,
        acceptingEmergency: acceptingEmergency,
        consultationFeeNgn: consultationFeeNgn,
        latitude: latitude,
        longitude: longitude,
      );
      emitMessage('${type.shortLabel} registered in SPEC_HEALTH directory.');
      return true;
    } catch (e) {
      emitMessage('Registration failed.');
      return false;
    }
  }

  Future<bool> saveEmergencyProfile({
    required String fullName,
    required String bloodGroup,
    required String genotype,
    required String allergies,
    required String chronicConditions,
    required String currentMedications,
    required String contactName,
    required String contactPhone,
    required String preferredHospital,
    required String medicalNotes,
    required bool organDonor,
  }) async {
    try {
      await repository.saveEmergencyProfile(
        userId: currentUserId,
        fullName: fullName,
        bloodGroup: bloodGroup,
        genotype: genotype,
        allergies: allergies,
        chronicConditions: chronicConditions,
        currentMedications: currentMedications,
        emergencyContactName: contactName,
        emergencyContactPhone: contactPhone,
        preferredHospital: preferredHospital,
        medicalNotes: medicalNotes,
        organDonor: organDonor,
      );
      emitMessage('Emergency Medical ID saved securely.');
      return true;
    } catch (_) {
      emitMessage('Could not save Medical ID.');
      return false;
    }
  }

  Future<bool> broadcastEmergency({
    required EmergencyCategory category,
    required EmergencySeverity severity,
    required String description,
    required String contactPhone,
    required String city,
  }) async {
    try {
      await repository.createEmergencyAlert(
        requesterId: currentUserId,
        requesterName: myDisplayName,
        category: category,
        severity: severity,
        description: description,
        contactPhone: contactPhone.isNotEmpty ? contactPhone : (profile?.phone ?? ''),
        city: city.isNotEmpty ? city : (profile?.city ?? ''),
        bloodGroup: emergencyProfile?.bloodGroup ?? '',
        allergies: emergencyProfile?.allergies ?? '',
        latitude: myLat,
        longitude: myLng,
      );
      emitMessage('Emergency SOS broadcast sent to nearby responders.');
      return true;
    } catch (_) {
      emitMessage('Failed to send SOS alert.');
      return false;
    }
  }

  Future<void> respondToEmergency(EmergencyAlert alert) async {
    try {
      await repository.respondToEmergency(
        alert,
        currentUserId,
        myDisplayName,
        currentRole,
      );
      emitMessage('You accepted this emergency alert. Contact ${alert.requesterName}.');
    } catch (_) {
      emitMessage('Unable to accept alert.');
    }
  }

  Future<void> updateEmergencyStatus(String alertId, EmergencyStatus status) async {
    try {
      await repository.updateEmergencyStatus(alertId, status);
      emitMessage('Emergency marked ${status.label}.');
    } catch (_) {
      emitMessage('Status update failed.');
    }
  }

  Future<Consultation?> openConsultationWithPeer(
    DirectoryEntry peer, {
    String subject = '',
    String initialMessage = '',
  }) async {
    try {
      return await repository.getOrCreateConsultation(
        myUid: currentUserId,
        myName: myDisplayName,
        peerUid: peer.userId,
        peerName: peer.displayName,
        peerRole: CareRole.fromRaw(peer.careRole),
        specialty: peer.specialty,
        subject: subject,
        feeNgn: peer.consultationFeeNgn,
        initialMessage: initialMessage,
      );
    } catch (_) {
      emitMessage('Could not open consultation.');
      return null;
    }
  }

  Future<Consultation?> autoMatchNearestPractitioner({CareRole? roleFilter}) async {
    final candidates = directory
        .where((e) => e.userId != currentUserId)
        .where((e) => CareRole.fromRaw(e.careRole).isPractitioner)
        .where((e) => e.available)
        .where((e) => roleFilter == null || CareRole.fromRaw(e.careRole) == roleFilter)
        .toList();
    if (candidates.isEmpty) {
      emitMessage('No available practitioners online right now.');
      return null;
    }
    candidates.sort((a, b) {
      final da = haversineKm(myLat, myLng, a.latitude, a.longitude) ?? 99999;
      final db = haversineKm(myLat, myLng, b.latitude, b.longitude) ?? 99999;
      return da.compareTo(db);
    });
    final best = candidates.first;
    final room = await openConsultationWithPeer(
      best,
      subject:
          'Auto-matched (${best.specialty.isNotEmpty ? best.specialty : CareRole.fromRaw(best.careRole).shortLabel})',
    );
    if (room != null) {
      emitMessage('Matched with ${best.displayName}!');
    }
    return room;
  }

  void startWatchingMessages(Consultation consultation) {
    if (_observedRoomId == consultation.id) return;
    _observedRoomId = consultation.id;
    _messageSub?.cancel();
    messagesLoading = true;
    notifyListeners();
    _messageSub =
        repository.observeMessages(currentUserId, consultation).listen((list) {
      messages = list;
      messagesLoading = false;
      notifyListeners();
    });
  }

  Future<void> sendChatMessage(
    Consultation consultation,
    String body,
    MessageType type,
  ) async {
    try {
      await repository.sendMessage(
        consultation: consultation,
        senderId: currentUserId,
        senderName: myDisplayName,
        senderRole: currentRole,
        body: body,
        messageType: type,
      );
    } catch (_) {
      emitMessage('Failed to send message.');
    }
  }

  Future<void> sendAttachmentMessage(
    Consultation consultation,
    MessageType type,
    String fileName,
    String mimeType,
    int sizeBytes,
    String base64Data, {
    int? audioDurationSec,
  }) async {
    try {
      await repository.sendAttachmentMessage(
        consultation: consultation,
        senderId: currentUserId,
        senderName: myDisplayName,
        senderRole: currentRole,
        messageType: type,
        fileName: fileName,
        mimeType: mimeType,
        sizeBytes: sizeBytes,
        base64Data: base64Data,
        audioDurationSec: audioDurationSec,
      );
    } catch (_) {
      emitMessage('Could not send attachment.');
    }
  }

  void startOutgoingCall(Consultation consultation, CallMode mode) {
    final peerUid = consultation.participantIds
            .firstWhere((id) => id != currentUserId, orElse: () => '')
            .isNotEmpty
        ? consultation.participantIds
            .firstWhere((id) => id != currentUserId)
        : (consultation.doctorId == currentUserId
            ? consultation.patientId
            : consultation.doctorId);
    final peerName = consultation.doctorId == currentUserId
        ? consultation.patientName
        : consultation.doctorName;
    activeCall = ActiveCallSession(
      consultation: consultation,
      peerUid: peerUid,
      peerName: peerName.isNotEmpty ? peerName : 'SPEC_HEALTH Member',
      mode: mode,
      isCaller: true,
    );
    notifyListeners();
  }

  void acceptIncomingCall(IncomingCall call) {
    incomingCall = null;
    final room = consultations.firstWhere(
      (r) => r.id == call.consultationId,
      orElse: () => Consultation(
        id: call.consultationId,
        participantIds: [currentUserId, call.fromUid],
        patientId: call.fromUid,
        patientName: call.callerName,
        doctorId: currentUserId,
        doctorName: myDisplayName,
        subject: 'Incoming Call',
      ),
    );
    activeCall = ActiveCallSession(
      consultation: room,
      peerUid: call.fromUid,
      peerName: call.callerName,
      mode: CallMode.fromRaw(call.callType),
      isCaller: false,
      remoteOfferJson: call.offerJson,
    );
    notifyListeners();
    final buffered = _pendingIncomingIce.remove(call.consultationId) ?? [];
    if (buffered.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 400), () {
        for (final s in buffered) {
          _callSignalsController.add(s);
        }
      });
    }
  }

  void rejectIncomingCall(IncomingCall call) {
    incomingCall = null;
    _pendingIncomingIce.remove(call.consultationId);
    notifyListeners();
    repository.publishCallSignal(
      consultationId: call.consultationId,
      senderId: currentUserId,
      recipientId: call.fromUid,
      type: 'call:reject',
      callType: call.callType,
      callerName: myDisplayName,
      payloadJson: '{}',
    );
  }

  void sendCallSignal(String type, String callType, String payloadJson) {
    final session = activeCall;
    if (session == null) return;
    repository.publishCallSignal(
      consultationId: session.consultation.id,
      senderId: currentUserId,
      recipientId: session.peerUid,
      type: type,
      callType: callType,
      callerName: myDisplayName,
      payloadJson: payloadJson,
    );
  }

  Future<void> endActiveCall(int durationSec, {String status = 'COMPLETED'}) async {
    final session = activeCall;
    if (session == null) return;
    activeCall = null;
    notifyListeners();
    await repository.publishCallSignal(
      consultationId: session.consultation.id,
      senderId: currentUserId,
      recipientId: session.peerUid,
      type: 'call:hangup',
      callType: session.mode.wireValue,
      callerName: myDisplayName,
      payloadJson: '{}',
    );
    final label = session.mode == CallMode.video ? 'Video' : 'Audio';
    await repository.sendMessage(
      consultation: session.consultation,
      senderId: currentUserId,
      senderName: myDisplayName,
      senderRole: currentRole,
      body: '$label call • $status (${durationSec ~/ 60}m ${durationSec % 60}s)',
      messageType: MessageType.callLog,
      callType: session.mode.wireValue,
      callStatus: status,
      callDurationSec: durationSec,
    );
  }

  Future<PaymentRecord?> recordServicePayment({
    required String providerId,
    required String providerName,
    String? institutionId,
    Consultation? consultation,
    required String serviceType,
    required String serviceName,
    required int amountNgn,
    required PaymentMethod method,
    required String insuranceRef,
    required String note,
  }) async {
    try {
      final rec = await repository.recordPayment(
        payerId: currentUserId,
        payerName: myDisplayName,
        providerId: providerId,
        providerName: providerName,
        institutionId: institutionId,
        consultation: consultation,
        serviceType: serviceType,
        serviceName: serviceName,
        amountNgn: amountNgn,
        paymentMethod: method,
        insuranceRef: insuranceRef,
        note: note,
      );
      emitMessage('Receipt ${rec.paymentReference} recorded.');
      return rec;
    } catch (e) {
      emitMessage(e.toString().replaceFirst('Exception: ', ''));
      return null;
    }
  }

  Future<bool> addPatient({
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
    try {
      await repository.addPatient(
        ownerId: currentUserId,
        fullName: fullName,
        age: age,
        gender: gender,
        village: village,
        phone: phone,
        bloodGroup: bloodGroup,
        history: history,
        allergies: allergies,
        consent: consent,
      );
      emitMessage('Patient record saved.');
      return true;
    } catch (_) {
      emitMessage('Could not save patient.');
      return false;
    }
  }

  Future<bool> addCase({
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
    try {
      await repository.addCase(
        ownerId: currentUserId,
        patientName: patientName,
        symptoms: symptoms,
        duration: duration,
        priority: priority,
        clinicLocation: clinicLocation,
        assignedDoctorId: assignedDoctorId,
        assignedDoctorName: assignedDoctorName,
        systolicBp: systolicBp,
        diastolicBp: diastolicBp,
        heartRate: heartRate,
        temperatureC: temperatureC,
        spo2: spo2,
      );
      emitMessage('Clinical case created.');
      return true;
    } catch (_) {
      emitMessage('Could not create case.');
      return false;
    }
  }

  Future<void> updateCaseNotes(
    String caseId,
    CaseStatus status,
    String notes,
    String prescriptions,
  ) async {
    await repository.updateCaseNotes(caseId, status, notes, prescriptions);
    emitMessage('Case updated.');
  }

  Future<bool> submitComplaint({
    required String facilityName,
    required ComplaintCategory category,
    required CasePriority severity,
    required String title,
    required String description,
  }) async {
    try {
      await repository.addComplaint(
        reporterId: currentUserId,
        reporterName: myDisplayName,
        facilityName: facilityName,
        category: category,
        severity: severity,
        title: title,
        description: description,
      );
      emitMessage('Feedback ticket submitted.');
      return true;
    } catch (_) {
      emitMessage('Submission failed.');
      return false;
    }
  }

  Future<void> markNotificationRead(String id) =>
      repository.markNotificationRead(id);

  Future<void> activateSubscription(
    SubscriptionPlan plan,
    String paystackRef,
    String paymentMode,
  ) async {
    await repository.activateSubscription(
      userId: currentUserId,
      userName: myDisplayName,
      plan: plan,
      paystackRef: paystackRef,
      paymentMode: paymentMode,
      currentExpiryMs: profile?.subscriptionExpiresAtMs ?? 0,
    );
    emitMessage('${plan.shortLabel} consultation pass activated.');
  }

  Future<void> ensureWalletExists() async {
    final p = profile;
    if (p == null || !currentRole.isPractitioner) return;
    await repository.ensureWalletAndSyncBank(
      userId: currentUserId,
      ownerName: myDisplayName,
      ownerRole: currentRole,
      bankName: p.bankName,
      accountNumber: p.accountNumber,
      accountName: p.accountName,
    );
  }

  Future<void> saveBankDetails(
    String bankName,
    String accountNumber,
    String accountName,
  ) async {
    await repository.saveBankDetails(
      userId: currentUserId,
      ownerName: myDisplayName,
      ownerRole: currentRole,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
    );
    emitMessage('Bank account saved for payouts.');
  }

  Future<void> requestWithdrawal(
    int amountNgn,
    String bankName,
    String accountNumber,
    String accountName,
  ) async {
    try {
      final req = await repository.requestWithdrawal(
        userId: currentUserId,
        userName: myDisplayName,
        userRole: currentRole,
        amountNgn: amountNgn,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
      );
      emitMessage('Withdrawal request submitted (${req.reference}).');
    } catch (e) {
      emitMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> uploadVerificationDoc(
    VerificationDocType docType,
    String fileName,
    String mimeType,
    int sizeBytes,
    String base64Data,
  ) async {
    await repository.uploadVerificationDoc(
      userId: currentUserId,
      userName: myDisplayName,
      userRole: currentRole,
      docType: docType,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      base64Data: base64Data,
    );
    emitMessage('$fileName uploaded.');
  }

  Future<void> deleteVerificationDoc(String docId) async {
    await repository.deleteVerificationDoc(currentUserId, docId);
    emitMessage('Document removed.');
  }

  // Admin actions
  Future<void> verifyInstitution(String id, String status) async {
    await repository.verifyInstitution(id, status);
    emitMessage('Institution status updated to $status.');
  }

  Future<void> adminUpdatePractitionerStatus(
    String userId,
    String approvalStatus,
    String licenceStatus,
  ) async {
    await repository.adminUpdatePractitionerStatus(
      userId,
      approvalStatus,
      licenceStatus,
    );
    emitMessage('User status updated to $approvalStatus.');
  }

  Future<void> adminReviewDoc(String docId, String status) async {
    await repository.adminReviewVerificationDoc(docId, status);
    emitMessage('Document marked $status.');
  }

  Future<void> adminRemoveUser(String userId, {bool deleteProfile = false}) async {
    await repository.adminRemoveUser(userId, deleteProfile: deleteProfile);
    emitMessage('User removed from directory.');
  }

  Future<void> adminDeleteInstitution(String institutionId) async {
    await repository.adminDeleteInstitution(institutionId);
    emitMessage('Facility deleted.');
  }

  Future<void> adminRespondComplaint(
    ComplaintTicket ticket,
    ComplaintStatus status,
    String reply,
  ) async {
    await repository.adminRespondToComplaint(ticket, status, reply);
    emitMessage('Reply sent to ${ticket.reporterName}.');
  }

  Future<void> adminProcessWithdrawal(
    WithdrawalRequest request,
    WithdrawalStatus status,
    String note,
  ) async {
    await repository.adminProcessWithdrawal(
      request,
      status,
      note,
      myDisplayName,
    );
    emitMessage('Withdrawal marked ${status.label}.');
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _messageSub?.cancel();
    _callSignalsController.close();
    super.dispose();
  }
}
