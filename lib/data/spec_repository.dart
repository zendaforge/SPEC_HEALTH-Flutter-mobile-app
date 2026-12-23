import 'spec_models.dart';

abstract class SpecRepository {
  bool get isLiveFirebase;

  // Profile & Directory
  Stream<UserProfile?> observeProfile(String userId);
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
  });
  Future<void> toggleAvailability(String userId, bool available);
  Future<void> updateMyLocation(String userId, String city, double lat, double lng);
  Stream<List<DirectoryEntry>> observeDirectory(String userId);

  // Institutions
  Stream<List<Institution>> observeInstitutions(String userId);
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
  });
  Future<void> verifyInstitution(String institutionId, String status);

  // Emergency
  Stream<EmergencyProfile?> observeEmergencyProfile(String userId);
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
  });
  Stream<List<EmergencyAlert>> observeActiveEmergencies(String userId);
  Stream<List<EmergencyAlert>> observeMyEmergencies(String userId);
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
  });
  Future<void> respondToEmergency(
    EmergencyAlert alert,
    String responderId,
    String responderName,
    CareRole responderRole,
  );
  Future<void> updateEmergencyStatus(String alertId, EmergencyStatus status);

  // Consultations & Messages
  Stream<List<Consultation>> observeConsultations(String userId);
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
  });
  Stream<List<ConsultationMessage>> observeMessages(
    String userId,
    Consultation consultation,
  );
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
  });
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
  });

  // WebRTC Signaling
  Stream<CallSignal> observeIncomingCallSignals(String userId);
  Future<void> publishCallSignal({
    required String consultationId,
    required String senderId,
    required String recipientId,
    required String type,
    required String callType,
    required String callerName,
    required String payloadJson,
  });
  Future<void> deleteCallSignalQuietly(String signalId);

  // Patients & Cases
  Stream<List<PatientRecord>> observePatients(String userId);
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
  });
  Stream<List<ClinicalCase>> observeCases(String userId);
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
  });
  Future<void> updateCaseNotes(
    String caseId,
    CaseStatus status,
    String notes,
    String prescriptions,
  );

  // Payments
  Stream<List<PaymentRecord>> observePayments(String userId);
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
  });

  // Complaints & Notifications
  Stream<List<ComplaintTicket>> observeComplaints(String userId);
  Future<void> addComplaint({
    required String reporterId,
    required String reporterName,
    required String facilityName,
    required ComplaintCategory category,
    required CasePriority severity,
    required String title,
    required String description,
  });
  Stream<List<NotificationItem>> observeNotifications(String userId);
  Future<void> markNotificationRead(String id);

  // Subscriptions
  Stream<List<SubscriptionRecord>> observeMySubscriptions(String userId);
  Future<void> activateSubscription({
    required String userId,
    required String userName,
    required SubscriptionPlan plan,
    required String paystackRef,
    required String paymentMode,
    required int currentExpiryMs,
  });

  // Wallet & Withdrawals
  Stream<WalletAccount?> observeWallet(String userId);
  Future<void> ensureWalletAndSyncBank({
    required String userId,
    required String ownerName,
    required CareRole ownerRole,
    required String bankName,
    required String accountNumber,
    required String accountName,
  });
  Future<void> saveBankDetails({
    required String userId,
    required String ownerName,
    required CareRole ownerRole,
    required String bankName,
    required String accountNumber,
    required String accountName,
  });
  Stream<List<WithdrawalRequest>> observeMyWithdrawals(String userId);
  Future<WithdrawalRequest> requestWithdrawal({
    required String userId,
    required String userName,
    required CareRole userRole,
    required int amountNgn,
    required String bankName,
    required String accountNumber,
    required String accountName,
  });

  // Verification Docs
  Stream<List<VerificationDoc>> observeMyVerificationDocs(String userId);
  Future<void> uploadVerificationDoc({
    required String userId,
    required String userName,
    required CareRole userRole,
    required VerificationDocType docType,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String base64Data,
  });
  Future<void> deleteVerificationDoc(String userId, String docId);

  // Admin Streams & Actions
  Stream<List<UserProfile>> observeAllUsersAdmin();
  Stream<List<WithdrawalRequest>> observeAllWithdrawalsAdmin();
  Stream<List<VerificationDoc>> observeAllVerificationDocsAdmin();
  Stream<List<PaymentRecord>> observeAllPaymentsAdmin();
  Stream<List<SubscriptionRecord>> observeAllSubscriptionsAdmin();
  Stream<List<ComplaintTicket>> observeAllComplaintsAdmin();
  Stream<List<EmergencyAlert>> observeAllEmergenciesAdmin();
  Stream<List<Consultation>> observeAllConsultationsAdmin();
  Future<void> adminUpdatePractitionerStatus(
    String userId,
    String approvalStatus,
    String licenceStatus,
  );
  Future<void> adminReviewVerificationDoc(String docId, String status);
  Future<void> adminRemoveUser(String userId, {bool deleteProfile = false});
  Future<void> adminDeleteInstitution(String institutionId);
  Future<void> adminRespondToComplaint(
    ComplaintTicket ticket,
    ComplaintStatus status,
    String replyText,
  );
  Future<void> adminProcessWithdrawal(
    WithdrawalRequest request,
    WithdrawalStatus targetStatus,
    String adminNote,
    String processedBy,
  );
}
