import 'dart:math';
import 'package:intl/intl.dart';

const String kFirestoreDatabaseId =
    'ai-studio-android-specheal-4d5241d7-8013-476d-8d84-0af3cbbeb40b';

const List<String> kAdminEmails = [
  'zendaforge@gmail.com',
  'narravochannel@gmail.com',
];

enum CareRole {
  patient('PATIENT', 'Patient', 'Patient', false,
      'Book care, match nearby practitioners, chat, call & pay.', 0),
  doctor('DOCTOR', 'Medical Doctor', 'Doctor', true,
      'General consultations, triage, prescriptions & calls.', 10000),
  specialist('SPECIALIST', 'Medical Specialist', 'Specialist', true,
      'Cardiology, Pediatrics, OB-GYN, Surgery & specialist care.', 20000),
  nurse('NURSE', 'Registered Nurse', 'Nurse', true,
      'Nursing care, vitals monitoring, wound care & home visits.', 7000),
  midwife('MIDWIFE', 'Midwife / Maternal Care', 'Midwife', true,
      'Antenatal checks, maternal health, delivery & postnatal support.', 9000),
  pharmacist('PHARMACIST', 'Clinical Pharmacist', 'Pharmacist', true,
      'Medication reviews, dosage guidance & drug interactions.', 5000),
  labScientist('LAB_SCIENTIST', 'Lab Scientist', 'Lab', true,
      'Diagnostic test interpretation, lab orders & blood panels.', 8000),
  radiologist('RADIOLOGIST', 'Radiologist / Imaging', 'Radiology', true,
      'X-ray, ultrasound, CT & MRI imaging report reviews.', 15000),
  dentist('DENTIST', 'Dentist / Oral Care', 'Dentist', true,
      'Dental pain triage, oral health checks & treatment plans.', 10000),
  optometrist('OPTOMETRIST', 'Optometrist / Eye Care', 'Optometrist', true,
      'Vision exams, eye infection triage & lens prescriptions.', 9000),
  paramedic('PARAMEDIC', 'Paramedic / EMS', 'Paramedic', true,
      'Emergency response, stabilization & urgent dispatch.', 12000),
  therapist('THERAPIST', 'Therapist / Rehab', 'Therapist', true,
      'Counseling, recovery coaching & ongoing care support.', 12000),
  psychologist('PSYCHOLOGIST', 'Clinical Psychologist', 'Psychologist', true,
      'Mental health therapy, stress & trauma support sessions.', 14000),
  physiotherapist('PHYSIOTHERAPIST', 'Physiotherapist', 'Physio', true,
      'Mobility rehab, injury recovery & pain management.', 11000),
  nutritionist('NUTRITIONIST', 'Dietitian / Nutritionist', 'Nutrition', true,
      'Clinical diets, diabetes & maternal nutrition plans.', 7500),
  institution('INSTITUTION', 'Hospital / Lab Admin', 'Institution', true,
      'Manage hospital, clinic, diagnostic lab or pharmacy.', 15000),
  agent('AGENT', 'Community Health Agent', 'Agent', true,
      'Patient intake, field triage & community referrals.', 3000),
  admin('ADMIN', 'Platform Administrator', 'Admin', false,
      'Verify practitioners, institutions & oversee operations.', 0);

  final String wireName;
  final String label;
  final String shortLabel;
  final bool isPractitioner;
  final String description;
  final int defaultFeeNgn;

  const CareRole(
    this.wireName,
    this.label,
    this.shortLabel,
    this.isPractitioner,
    this.description,
    this.defaultFeeNgn,
  );

  static List<CareRole> get selectableRoles =>
      CareRole.values.where((r) => r != CareRole.admin).toList();

  static const List<CareRole> practitionerFilters = [
    CareRole.doctor,
    CareRole.specialist,
    CareRole.nurse,
    CareRole.midwife,
    CareRole.pharmacist,
    CareRole.labScientist,
    CareRole.radiologist,
    CareRole.dentist,
    CareRole.optometrist,
    CareRole.paramedic,
    CareRole.therapist,
    CareRole.psychologist,
    CareRole.physiotherapist,
    CareRole.nutritionist,
    CareRole.agent,
  ];

  static CareRole fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return CareRole.values.firstWhere(
      (r) => r.wireName == norm,
      orElse: () => CareRole.patient,
    );
  }
}

enum InstitutionType {
  hospital('HOSPITAL', 'General Hospital', 'Hospital'),
  clinic('CLINIC', 'Medical Clinic', 'Clinic'),
  diagnosticLab('DIAGNOSTIC_LAB', 'Diagnostic Lab', 'Lab'),
  pharmacy('PHARMACY', 'Pharmacy', 'Pharmacy'),
  emergencyCenter('EMERGENCY_CENTER', 'Emergency Center', 'Emergency'),
  maternityCenter('MATERNITY_CENTER', 'Maternity Center', 'Maternity'),
  dentalClinic('DENTAL_CLINIC', 'Dental Clinic', 'Dental');

  final String wireName;
  final String label;
  final String shortLabel;
  const InstitutionType(this.wireName, this.label, this.shortLabel);

  static InstitutionType fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return InstitutionType.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => InstitutionType.hospital,
    );
  }
}

enum EmergencyCategory {
  cardiac('CARDIAC', 'Cardiac / Chest Pain'),
  trauma('TRAUMA', 'Trauma / Injury'),
  maternal('MATERNAL', 'Maternal / Labor'),
  pediatric('PEDIATRIC', 'Pediatric Urgent'),
  respiratory('RESPIRATORY', 'Breathing Difficulty'),
  stroke('STROKE', 'Stroke Symptoms'),
  general('GENERAL', 'General Emergency');

  final String wireName;
  final String label;
  const EmergencyCategory(this.wireName, this.label);

  static EmergencyCategory fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return EmergencyCategory.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => EmergencyCategory.general,
    );
  }
}

enum EmergencySeverity {
  critical('CRITICAL', 'Critical'),
  high('HIGH', 'High'),
  moderate('MODERATE', 'Moderate');

  final String wireName;
  final String label;
  const EmergencySeverity(this.wireName, this.label);

  static EmergencySeverity fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return EmergencySeverity.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => EmergencySeverity.high,
    );
  }
}

enum EmergencyStatus {
  active('ACTIVE', 'Active SOS'),
  responding('RESPONDING', 'Responder En Route'),
  resolved('RESOLVED', 'Resolved'),
  cancelled('CANCELLED', 'Cancelled');

  final String wireName;
  final String label;
  const EmergencyStatus(this.wireName, this.label);

  static EmergencyStatus fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return EmergencyStatus.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => EmergencyStatus.active,
    );
  }
}

enum CasePriority {
  low('LOW', 'Low'),
  medium('MEDIUM', 'Medium'),
  high('HIGH', 'High'),
  urgent('URGENT', 'Urgent');

  final String wireName;
  final String label;
  const CasePriority(this.wireName, this.label);

  static CasePriority fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return CasePriority.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => CasePriority.medium,
    );
  }
}

enum CaseStatus {
  submitted('SUBMITTED', 'Submitted'),
  open('OPEN', 'Open'),
  inReview('IN_REVIEW', 'In Review'),
  inProgress('IN_PROGRESS', 'In Progress'),
  resolved('RESOLVED', 'Resolved'),
  closed('CLOSED', 'Closed');

  final String wireName;
  final String label;
  const CaseStatus(this.wireName, this.label);

  static CaseStatus fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return CaseStatus.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => CaseStatus.open,
    );
  }
}

enum ConsultationStatus {
  active('ACTIVE', 'Active'),
  scheduled('SCHEDULED', 'Scheduled'),
  closed('CLOSED', 'Closed');

  final String wireName;
  final String label;
  const ConsultationStatus(this.wireName, this.label);

  static ConsultationStatus fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return ConsultationStatus.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => ConsultationStatus.active,
    );
  }
}

enum MessageType {
  text('TEXT', 'Message'),
  note('NOTE', 'Note'),
  prescription('PRESCRIPTION', 'Rx'),
  callLog('CALL_LOG', 'Call'),
  paymentReceipt('PAYMENT_RECEIPT', 'Receipt'),
  labNote('LAB_NOTE', 'Lab'),
  voiceNote('VOICE_NOTE', 'Voice'),
  document('DOCUMENT', 'File');

  final String wireName;
  final String label;
  const MessageType(this.wireName, this.label);

  static MessageType fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return MessageType.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => MessageType.text,
    );
  }
}

enum PaymentMethod {
  paystack('PAYSTACK', 'Paystack', 'Card, transfer & USSD checkout'),
  insuranceHmo('INSURANCE_HMO', 'Insurance / HMO', 'HMO authorization reference'),
  bankTransferRef('BANK_TRANSFER_REF', 'Bank Transfer', 'Verified transfer reference'),
  clinicCounter('CLINIC_COUNTER', 'Facility Desk', 'Pay at hospital or lab counter'),
  sandboxWallet('SANDBOX_WALLET', 'Wallet Credit', 'Recorded instant receipt');

  final String wireName;
  final String label;
  final String subtitle;
  const PaymentMethod(this.wireName, this.label, this.subtitle);

  static PaymentMethod fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return PaymentMethod.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => PaymentMethod.paystack,
    );
  }
}

enum SubscriptionPlan {
  weekly('WEEKLY', '7 Days Access', '7 Days', 7, 3500, ''),
  monthly('MONTHLY', '1 Month Access', '1 Month', 30, 10000, 'Popular'),
  quarterly('QUARTERLY', '3 Months Access', '3 Months', 90, 27000, 'Save 10%'),
  biannual('BIANNUAL', '6 Months Access', '6 Months', 180, 50000, 'Save 17%'),
  nineMonths('NINE_MONTHS', '9 Months Access', '9 Months', 270, 70000, 'Save 22%'),
  yearly('YEARLY', '1 Year Access', '1 Year', 365, 90000, 'Best Value');

  final String wireName;
  final String label;
  final String shortLabel;
  final int durationDays;
  final int amountNgn;
  final String badge;

  const SubscriptionPlan(
    this.wireName,
    this.label,
    this.shortLabel,
    this.durationDays,
    this.amountNgn,
    this.badge,
  );

  static SubscriptionPlan? fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    for (final p in SubscriptionPlan.values) {
      if (p.wireName == norm) return p;
    }
    return null;
  }
}

enum WithdrawalStatus {
  pending('PENDING', 'Pending Review'),
  approved('APPROVED', 'Approved'),
  disbursed('DISBURSED', 'Disbursed'),
  rejected('REJECTED', 'Rejected');

  final String wireName;
  final String label;
  const WithdrawalStatus(this.wireName, this.label);

  static WithdrawalStatus fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return WithdrawalStatus.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => WithdrawalStatus.pending,
    );
  }
}

enum VerificationDocType {
  license('LICENSE', 'Medical License'),
  degree('DEGREE', 'Degree / Certificate'),
  idCard('ID_CARD', 'Government ID'),
  facilityCert('FACILITY_CERT', 'Facility Accreditation'),
  other('OTHER', 'Supporting Document');

  final String wireName;
  final String label;
  const VerificationDocType(this.wireName, this.label);

  static VerificationDocType fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return VerificationDocType.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => VerificationDocType.license,
    );
  }
}

enum ComplaintCategory {
  clinicalCare('CLINICAL_CARE', 'Clinical Care'),
  billing('BILLING', 'Billing & Payments'),
  staffConduct('STAFF_CONDUCT', 'Staff Conduct'),
  technical('TECHNICAL', 'Calls / App Issue'),
  other('OTHER', 'Other');

  final String wireName;
  final String label;
  const ComplaintCategory(this.wireName, this.label);

  static ComplaintCategory fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return ComplaintCategory.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => ComplaintCategory.other,
    );
  }
}

enum ComplaintStatus {
  submitted('SUBMITTED', 'Submitted'),
  open('OPEN', 'Open'),
  underReview('UNDER_REVIEW', 'Under Review'),
  inProgress('IN_PROGRESS', 'In Progress'),
  resolved('RESOLVED', 'Resolved'),
  closed('CLOSED', 'Closed');

  final String wireName;
  final String label;
  const ComplaintStatus(this.wireName, this.label);

  static ComplaintStatus fromRaw(String? raw) {
    final norm = (raw ?? '').trim().toUpperCase();
    return ComplaintStatus.values.firstWhere(
      (e) => e.wireName == norm,
      orElse: () => ComplaintStatus.open,
    );
  }
}

enum CallMode {
  audio('AUDIO', 'Audio Call'),
  video('VIDEO', 'Video Call');

  final String wireValue;
  final String label;
  const CallMode(this.wireValue, this.label);

  static CallMode fromRaw(String? raw) =>
      (raw ?? '').toUpperCase() == 'VIDEO' ? CallMode.video : CallMode.audio;
}

const List<String> kSpecMedicalSpecialties = [
  'General Practice',
  'Internal Medicine',
  'Cardiology',
  'Pediatrics',
  'Obstetrics & Gynecology',
  'Midwifery & Maternal Care',
  'General Surgery',
  'Orthopedics',
  'Dermatology',
  'Neurology',
  'Psychiatry',
  'Clinical Psychology',
  'Dentistry & Oral Care',
  'Optometry & Ophthalmology',
  'Radiology & Imaging',
  'Medical Laboratory Science',
  'Clinical Pharmacy',
  'Emergency & Trauma',
  'Physiotherapy & Rehab',
  'Nutrition & Dietetics',
  'Nursing Care',
  'Public Health',
];

const List<String> kSpecNigerianBanks = [
  'Access Bank',
  'Citibank Nigeria',
  'Ecobank Nigeria',
  'Fidelity Bank',
  'First Bank of Nigeria',
  'First City Monument Bank (FCMB)',
  'Guaranty Trust Bank (GTBank)',
  'Keystone Bank',
  'Kuda Bank',
  'Moniepoint MFB',
  'OPay',
  'PalmPay',
  'Polaris Bank',
  'Providus Bank',
  'Stanbic IBTC Bank',
  'Sterling Bank',
  'Union Bank',
  'United Bank for Africa (UBA)',
  'Wema Bank',
  'Zenith Bank',
];

class CityCoordinatePreset {
  final String name;
  final double lat;
  final double lng;
  const CityCoordinatePreset(this.name, this.lat, this.lng);
}

const List<CityCoordinatePreset> kMajorCityPresets = [
  CityCoordinatePreset('Lagos (Victoria Island)', 6.4281, 3.4219),
  CityCoordinatePreset('Lagos (Ikeja)', 6.6018, 3.3515),
  CityCoordinatePreset('Abuja (Wuse II)', 9.0765, 7.4790),
  CityCoordinatePreset('Port Harcourt', 4.8156, 7.0498),
  CityCoordinatePreset('Kano', 12.0022, 8.5920),
  CityCoordinatePreset('Ibadan', 7.3775, 3.9470),
  CityCoordinatePreset('Enugu', 6.4584, 7.5464),
  CityCoordinatePreset('Accra', 5.6037, -0.1870),
  CityCoordinatePreset('Nairobi', -1.2921, 36.8219),
  CityCoordinatePreset('London', 51.5074, -0.1278),
  CityCoordinatePreset('New York', 40.7128, -74.0060),
];

class ServiceCatalogItem {
  final String serviceType;
  final String title;
  final String description;
  final int defaultAmountNgn;
  const ServiceCatalogItem(
    this.serviceType,
    this.title,
    this.description,
    this.defaultAmountNgn,
  );
}

const List<ServiceCatalogItem> kSpecServiceCatalog = [
  ServiceCatalogItem('CONSULTATION', 'Doctor Telemedicine Consult',
      'Encrypted chat, voice & video consultation', 10000),
  ServiceCatalogItem('SPECIALIST', 'Specialist Evaluation',
      'Cardiology, Pediatrics, OB-GYN, Surgery review', 20000),
  ServiceCatalogItem('NURSING', 'Nurse Care / Home Triage',
      'Nursing assessment and vitals follow-up', 7000),
  ServiceCatalogItem('MIDWIFERY', 'Maternal / Midwife Visit',
      'Antenatal check, delivery prep & postnatal guidance', 9000),
  ServiceCatalogItem('PHARMACY', 'Pharmacist Medication Review',
      'Dosage check & prescription counseling', 5000),
  ServiceCatalogItem('LAB_PANEL', 'Diagnostic Lab Panel',
      'Blood panel, malaria, glucose & report review', 15000),
  ServiceCatalogItem('RADIOLOGY', 'Imaging & Scan Review',
      'X-ray, ultrasound, CT or MRI report consult', 15000),
  ServiceCatalogItem('DENTAL', 'Dental Consultation',
      'Oral pain assessment, checkup & care plan', 10000),
  ServiceCatalogItem('OPTOMETRY', 'Eye & Vision Exam',
      'Sight check, irritation triage & lens guidance', 9000),
  ServiceCatalogItem('PSYCHOLOGY', 'Mental Health Session',
      'Private psychologist therapy & stress support', 14000),
  ServiceCatalogItem('PHYSIOTHERAPY', 'Physiotherapy Rehab',
      'Mobility assessment & pain recovery guidance', 11000),
  ServiceCatalogItem('NUTRITION', 'Clinical Nutrition Plan',
      'Dietitian meal planning & metabolic guidance', 7500),
  ServiceCatalogItem('EMERGENCY_TRIAGE', 'Priority Emergency Triage',
      'Immediate paramedic/ER coordination', 12000),
  ServiceCatalogItem('MONTHLY_CARE', 'Monthly Family Care Plan',
      'Ongoing telemedicine check-ins & records', 35000),
];

// ---------- Helpers ----------

double? haversineKm(double? lat1, double? lon1, double? lat2, double? lon2) {
  if (lat1 == null || lon1 == null || lat2 == null || lon2 == null) return null;
  const r = 6371.0;
  final dLat = _toRad(lat2 - lat1);
  final dLon = _toRad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_toRad(lat1)) *
          cos(_toRad(lat2)) *
          sin(dLon / 2) *
          sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return r * c;
}

double _toRad(double deg) => deg * pi / 180.0;

String formatDistance(double? km) {
  if (km == null) return 'Location unset';
  if (km < 1.0) return '${(km * 1000).toInt()} m away';
  if (km < 10.0) return '${km.toStringAsFixed(1)} km away';
  return '${km.toStringAsFixed(0)} km away';
}

final NumberFormat _ngnFormat = NumberFormat('#,##0', 'en_US');

String formatNgn(int amount, {bool zeroAsFree = true}) {
  if (amount <= 0) return zeroAsFree ? 'Free / Quote' : '₦0';
  return '₦${_ngnFormat.format(amount)}';
}

String formatShortTime(int? epochMs) {
  if (epochMs == null || epochMs <= 0) return '';
  return DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(epochMs));
}

String formatShortDate(int? epochMs) {
  if (epochMs == null || epochMs <= 0) return 'Just now';
  return DateFormat('MMM d, HH:mm')
      .format(DateTime.fromMillisecondsSinceEpoch(epochMs));
}

String formatExpiryDate(int epochMs) {
  if (epochMs <= 0) return 'Inactive';
  return DateFormat('MMM d, yyyy')
      .format(DateTime.fromMillisecondsSinceEpoch(epochMs));
}

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String formatDuration(int sec) {
  final m = (sec ~/ 60).toString().padLeft(2, '0');
  final s = (sec % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

bool isSubscriptionActive(UserProfile? profile) {
  if (profile == null) return false;
  final role = CareRole.fromRaw(profile.careRole);
  if (role.isPractitioner || role == CareRole.admin) return true;
  return profile.subscriptionExpiresAtMs >
      DateTime.now().millisecondsSinceEpoch;
}

int subscriptionDaysLeft(UserProfile? profile) {
  final exp = profile?.subscriptionExpiresAtMs ?? 0;
  final diff = exp - DateTime.now().millisecondsSinceEpoch;
  if (diff <= 0) return 0;
  return (diff + 86399999) ~/ 86400000;
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is double) return v.round();
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double? _toDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _toMs(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  // Support Firestore Timestamp without importing cloud_firestore in pure models
  try {
    final ms = (v as dynamic).millisecondsSinceEpoch;
    if (ms is int) return ms;
  } catch (_) {}
  if (v is DateTime) return v.millisecondsSinceEpoch;
  if (v is String) return int.tryParse(v);
  return null;
}

// ---------- Auth User ----------

class SpecAuthUser {
  final String uid;
  final String displayName;
  final String email;
  final bool isDemo;

  const SpecAuthUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.isDemo = false,
  });
}

// ---------- Models ----------

class UserProfile {
  final String id;
  final String userId;
  final String displayName;
  final String email;
  final String phone;
  final String city;
  final String address;
  final String clinicName;
  final String careRole;
  final String specialty;
  final String licenseNumber;
  final int consultationFeeNgn;
  final bool available;
  final double? latitude;
  final double? longitude;
  final String approvalStatus;
  final String licenceStatus;
  final String activePlan;
  final String subscriptionPlan;
  final int subscriptionExpiresAtMs;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String? photoBase64;
  final int verificationDocCount;
  final String? institutionId;
  final String? photoUrl;
  final bool roleConfirmed;
  final int? createdAtMs;
  final int? updatedAtMs;

  const UserProfile({
    this.id = '',
    this.userId = '',
    this.displayName = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.address = '',
    this.clinicName = '',
    this.careRole = 'PATIENT',
    this.specialty = '',
    this.licenseNumber = '',
    this.consultationFeeNgn = 0,
    this.available = true,
    this.latitude,
    this.longitude,
    this.approvalStatus = 'APPROVED',
    this.licenceStatus = 'NOT_APPLICABLE',
    this.activePlan = 'STANDARD',
    this.subscriptionPlan = '',
    this.subscriptionExpiresAtMs = 0,
    this.bankName = '',
    this.accountNumber = '',
    this.accountName = '',
    this.photoBase64,
    this.verificationDocCount = 0,
    this.institutionId,
    this.photoUrl,
    this.roleConfirmed = false,
    this.createdAtMs,
    this.updatedAtMs,
  });

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? phone,
    String? city,
    String? address,
    String? clinicName,
    String? careRole,
    String? specialty,
    String? licenseNumber,
    int? consultationFeeNgn,
    bool? available,
    double? latitude,
    double? longitude,
    String? approvalStatus,
    String? licenceStatus,
    String? subscriptionPlan,
    int? subscriptionExpiresAtMs,
    String? bankName,
    String? accountNumber,
    String? accountName,
    String? photoBase64,
    int? verificationDocCount,
    bool? roleConfirmed,
    int? updatedAtMs,
  }) =>
      UserProfile(
        id: id,
        userId: userId,
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        city: city ?? this.city,
        address: address ?? this.address,
        clinicName: clinicName ?? this.clinicName,
        careRole: careRole ?? this.careRole,
        specialty: specialty ?? this.specialty,
        licenseNumber: licenseNumber ?? this.licenseNumber,
        consultationFeeNgn: consultationFeeNgn ?? this.consultationFeeNgn,
        available: available ?? this.available,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        approvalStatus: approvalStatus ?? this.approvalStatus,
        licenceStatus: licenceStatus ?? this.licenceStatus,
        activePlan: activePlan,
        subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
        subscriptionExpiresAtMs:
            subscriptionExpiresAtMs ?? this.subscriptionExpiresAtMs,
        bankName: bankName ?? this.bankName,
        accountNumber: accountNumber ?? this.accountNumber,
        accountName: accountName ?? this.accountName,
        photoBase64: photoBase64 ?? this.photoBase64,
        verificationDocCount: verificationDocCount ?? this.verificationDocCount,
        institutionId: institutionId,
        photoUrl: photoUrl,
        roleConfirmed: roleConfirmed ?? this.roleConfirmed,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory UserProfile.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      UserProfile(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? id,
        displayName: m['displayName'] as String? ?? '',
        email: m['email'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        city: m['city'] as String? ?? '',
        address: m['address'] as String? ?? '',
        clinicName: m['clinicName'] as String? ?? '',
        careRole: m['careRole'] as String? ?? 'PATIENT',
        specialty: m['specialty'] as String? ?? '',
        licenseNumber: m['licenseNumber'] as String? ?? '',
        consultationFeeNgn: _toInt(m['consultationFeeNgn']),
        available: m['available'] as bool? ?? true,
        latitude: _toDoubleOrNull(m['latitude']),
        longitude: _toDoubleOrNull(m['longitude']),
        approvalStatus: m['approvalStatus'] as String? ?? 'APPROVED',
        licenceStatus: m['licenceStatus'] as String? ?? 'NOT_APPLICABLE',
        activePlan: m['activePlan'] as String? ?? 'STANDARD',
        subscriptionPlan: m['subscriptionPlan'] as String? ?? '',
        subscriptionExpiresAtMs: _toInt(m['subscriptionExpiresAtMs']),
        bankName: m['bankName'] as String? ?? '',
        accountNumber: m['accountNumber'] as String? ?? '',
        accountName: m['accountName'] as String? ?? '',
        photoBase64: m['photoBase64'] as String?,
        verificationDocCount: _toInt(m['verificationDocCount']),
        institutionId: m['institutionId'] as String?,
        photoUrl: m['photoUrl'] as String?,
        roleConfirmed: m['roleConfirmed'] as bool? ?? false,
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'displayName': displayName,
        'email': email,
        'phone': phone,
        'city': city,
        'address': address,
        'clinicName': clinicName,
        'careRole': careRole,
        'specialty': specialty,
        'licenseNumber': licenseNumber,
        'consultationFeeNgn': consultationFeeNgn,
        'available': available,
        'latitude': latitude,
        'longitude': longitude,
        'approvalStatus': approvalStatus,
        'licenceStatus': licenceStatus,
        'activePlan': activePlan,
        'subscriptionPlan': subscriptionPlan,
        'subscriptionExpiresAtMs': subscriptionExpiresAtMs,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
        if (photoBase64 != null) 'photoBase64': photoBase64,
        'verificationDocCount': verificationDocCount,
        if (institutionId != null) 'institutionId': institutionId,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'roleConfirmed': roleConfirmed,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class DirectoryEntry {
  final String id;
  final String userId;
  final String displayName;
  final String careRole;
  final String specialty;
  final String clinicName;
  final String city;
  final String contactPhone;
  final String licenseNumber;
  final String licenceStatus;
  final String approvalStatus;
  final int consultationFeeNgn;
  final bool available;
  final double? latitude;
  final double? longitude;
  final String? institutionId;
  final String? photoBase64;
  final int verificationDocCount;
  final String bio;
  final int? createdAtMs;
  final int? updatedAtMs;

  const DirectoryEntry({
    this.id = '',
    this.userId = '',
    this.displayName = '',
    this.careRole = 'PATIENT',
    this.specialty = '',
    this.clinicName = '',
    this.city = '',
    this.contactPhone = '',
    this.licenseNumber = '',
    this.licenceStatus = 'PENDING',
    this.approvalStatus = 'APPROVED',
    this.consultationFeeNgn = 0,
    this.available = true,
    this.latitude,
    this.longitude,
    this.institutionId,
    this.photoBase64,
    this.verificationDocCount = 0,
    this.bio = '',
    this.createdAtMs,
    this.updatedAtMs,
  });

  DirectoryEntry copyWith({
    String? displayName,
    String? careRole,
    String? specialty,
    String? clinicName,
    String? city,
    String? contactPhone,
    String? licenseNumber,
    String? licenceStatus,
    String? approvalStatus,
    int? consultationFeeNgn,
    bool? available,
    double? latitude,
    double? longitude,
    String? photoBase64,
    int? verificationDocCount,
    String? bio,
    int? updatedAtMs,
  }) =>
      DirectoryEntry(
        id: id,
        userId: userId,
        displayName: displayName ?? this.displayName,
        careRole: careRole ?? this.careRole,
        specialty: specialty ?? this.specialty,
        clinicName: clinicName ?? this.clinicName,
        city: city ?? this.city,
        contactPhone: contactPhone ?? this.contactPhone,
        licenseNumber: licenseNumber ?? this.licenseNumber,
        licenceStatus: licenceStatus ?? this.licenceStatus,
        approvalStatus: approvalStatus ?? this.approvalStatus,
        consultationFeeNgn: consultationFeeNgn ?? this.consultationFeeNgn,
        available: available ?? this.available,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        institutionId: institutionId,
        photoBase64: photoBase64 ?? this.photoBase64,
        verificationDocCount: verificationDocCount ?? this.verificationDocCount,
        bio: bio ?? this.bio,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory DirectoryEntry.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      DirectoryEntry(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? id,
        displayName: m['displayName'] as String? ?? '',
        careRole: m['careRole'] as String? ?? 'PATIENT',
        specialty: m['specialty'] as String? ?? '',
        clinicName: m['clinicName'] as String? ?? '',
        city: m['city'] as String? ?? '',
        contactPhone: m['contactPhone'] as String? ?? '',
        licenseNumber: m['licenseNumber'] as String? ?? '',
        licenceStatus: m['licenceStatus'] as String? ?? 'PENDING',
        approvalStatus: m['approvalStatus'] as String? ?? 'APPROVED',
        consultationFeeNgn: _toInt(m['consultationFeeNgn']),
        available: m['available'] as bool? ?? true,
        latitude: _toDoubleOrNull(m['latitude']),
        longitude: _toDoubleOrNull(m['longitude']),
        institutionId: m['institutionId'] as String?,
        photoBase64: m['photoBase64'] as String?,
        verificationDocCount: _toInt(m['verificationDocCount']),
        bio: m['bio'] as String? ?? '',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'displayName': displayName,
        'careRole': careRole,
        'specialty': specialty,
        'clinicName': clinicName,
        'city': city,
        'contactPhone': contactPhone,
        'licenseNumber': licenseNumber,
        'licenceStatus': licenceStatus,
        'approvalStatus': approvalStatus,
        'consultationFeeNgn': consultationFeeNgn,
        'available': available,
        'latitude': latitude,
        'longitude': longitude,
        if (institutionId != null) 'institutionId': institutionId,
        if (photoBase64 != null) 'photoBase64': photoBase64,
        'verificationDocCount': verificationDocCount,
        'bio': bio,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class Institution {
  final String id;
  final String ownerId;
  final String name;
  final String institutionType;
  final String licenseNumber;
  final String hotline;
  final String emergencyHotline;
  final String city;
  final String address;
  final String operatingHours;
  final String servicesSummary;
  final String capacityNote;
  final bool acceptingEmergency;
  final int consultationFeeNgn;
  final String verificationStatus;
  final double? latitude;
  final double? longitude;
  final int? createdAtMs;
  final int? updatedAtMs;

  const Institution({
    this.id = '',
    this.ownerId = '',
    this.name = '',
    this.institutionType = 'HOSPITAL',
    this.licenseNumber = '',
    this.hotline = '',
    this.emergencyHotline = '',
    this.city = '',
    this.address = '',
    this.operatingHours = '24/7',
    this.servicesSummary = '',
    this.capacityNote = '',
    this.acceptingEmergency = false,
    this.consultationFeeNgn = 0,
    this.verificationStatus = 'REGISTERED',
    this.latitude,
    this.longitude,
    this.createdAtMs,
    this.updatedAtMs,
  });

  Institution copyWith({String? verificationStatus, int? updatedAtMs}) =>
      Institution(
        id: id,
        ownerId: ownerId,
        name: name,
        institutionType: institutionType,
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
        verificationStatus: verificationStatus ?? this.verificationStatus,
        latitude: latitude,
        longitude: longitude,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory Institution.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      Institution(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        ownerId: m['ownerId'] as String? ?? '',
        name: m['name'] as String? ?? '',
        institutionType: m['institutionType'] as String? ?? 'HOSPITAL',
        licenseNumber: m['licenseNumber'] as String? ?? '',
        hotline: m['hotline'] as String? ?? '',
        emergencyHotline: m['emergencyHotline'] as String? ?? '',
        city: m['city'] as String? ?? '',
        address: m['address'] as String? ?? '',
        operatingHours: m['operatingHours'] as String? ?? '24/7',
        servicesSummary: m['servicesSummary'] as String? ?? '',
        capacityNote: m['capacityNote'] as String? ?? '',
        acceptingEmergency: m['acceptingEmergency'] as bool? ?? false,
        consultationFeeNgn: _toInt(m['consultationFeeNgn']),
        verificationStatus: m['verificationStatus'] as String? ?? 'REGISTERED',
        latitude: _toDoubleOrNull(m['latitude']),
        longitude: _toDoubleOrNull(m['longitude']),
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'name': name,
        'institutionType': institutionType,
        'licenseNumber': licenseNumber,
        'hotline': hotline,
        'emergencyHotline': emergencyHotline,
        'city': city,
        'address': address,
        'operatingHours': operatingHours,
        'servicesSummary': servicesSummary,
        'capacityNote': capacityNote,
        'acceptingEmergency': acceptingEmergency,
        'consultationFeeNgn': consultationFeeNgn,
        'verificationStatus': verificationStatus,
        'latitude': latitude,
        'longitude': longitude,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class EmergencyProfile {
  final String id;
  final String userId;
  final String fullName;
  final String bloodGroup;
  final String genotype;
  final String allergies;
  final String chronicConditions;
  final String currentMedications;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String preferredHospital;
  final String medicalNotes;
  final bool organDonor;
  final int? updatedAtMs;

  const EmergencyProfile({
    this.id = '',
    this.userId = '',
    this.fullName = '',
    this.bloodGroup = 'O+',
    this.genotype = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.currentMedications = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.preferredHospital = '',
    this.medicalNotes = '',
    this.organDonor = false,
    this.updatedAtMs,
  });

  factory EmergencyProfile.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      EmergencyProfile(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? id,
        fullName: m['fullName'] as String? ?? '',
        bloodGroup: m['bloodGroup'] as String? ?? 'O+',
        genotype: m['genotype'] as String? ?? '',
        allergies: m['allergies'] as String? ?? '',
        chronicConditions: m['chronicConditions'] as String? ?? '',
        currentMedications: m['currentMedications'] as String? ?? '',
        emergencyContactName: m['emergencyContactName'] as String? ?? '',
        emergencyContactPhone: m['emergencyContactPhone'] as String? ?? '',
        preferredHospital: m['preferredHospital'] as String? ?? '',
        medicalNotes: m['medicalNotes'] as String? ?? '',
        organDonor: m['organDonor'] as bool? ?? false,
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'fullName': fullName,
        'bloodGroup': bloodGroup,
        'genotype': genotype,
        'allergies': allergies,
        'chronicConditions': chronicConditions,
        'currentMedications': currentMedications,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'preferredHospital': preferredHospital,
        'medicalNotes': medicalNotes,
        'organDonor': organDonor,
        'updatedAtMs': updatedAtMs,
      };
}

class EmergencyAlert {
  final String id;
  final String requesterId;
  final String requesterName;
  final String category;
  final String severity;
  final String status;
  final String description;
  final String contactPhone;
  final String city;
  final String bloodGroup;
  final String allergies;
  final double? latitude;
  final double? longitude;
  final String? responderId;
  final String? responderName;
  final String? responderRole;
  final int? createdAtMs;
  final int? updatedAtMs;

  const EmergencyAlert({
    this.id = '',
    this.requesterId = '',
    this.requesterName = '',
    this.category = 'GENERAL',
    this.severity = 'HIGH',
    this.status = 'ACTIVE',
    this.description = '',
    this.contactPhone = '',
    this.city = '',
    this.bloodGroup = '',
    this.allergies = '',
    this.latitude,
    this.longitude,
    this.responderId,
    this.responderName,
    this.responderRole,
    this.createdAtMs,
    this.updatedAtMs,
  });

  EmergencyAlert copyWith({
    String? status,
    String? responderId,
    String? responderName,
    String? responderRole,
    int? updatedAtMs,
  }) =>
      EmergencyAlert(
        id: id,
        requesterId: requesterId,
        requesterName: requesterName,
        category: category,
        severity: severity,
        status: status ?? this.status,
        description: description,
        contactPhone: contactPhone,
        city: city,
        bloodGroup: bloodGroup,
        allergies: allergies,
        latitude: latitude,
        longitude: longitude,
        responderId: responderId ?? this.responderId,
        responderName: responderName ?? this.responderName,
        responderRole: responderRole ?? this.responderRole,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory EmergencyAlert.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      EmergencyAlert(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        requesterId: m['requesterId'] as String? ?? '',
        requesterName: m['requesterName'] as String? ?? '',
        category: m['category'] as String? ?? 'GENERAL',
        severity: m['severity'] as String? ?? 'HIGH',
        status: m['status'] as String? ?? 'ACTIVE',
        description: m['description'] as String? ?? '',
        contactPhone: m['contactPhone'] as String? ?? '',
        city: m['city'] as String? ?? '',
        bloodGroup: m['bloodGroup'] as String? ?? '',
        allergies: m['allergies'] as String? ?? '',
        latitude: _toDoubleOrNull(m['latitude']),
        longitude: _toDoubleOrNull(m['longitude']),
        responderId: m['responderId'] as String?,
        responderName: m['responderName'] as String?,
        responderRole: m['responderRole'] as String?,
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'requesterId': requesterId,
        'requesterName': requesterName,
        'category': category,
        'severity': severity,
        'status': status,
        'description': description,
        'contactPhone': contactPhone,
        'city': city,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'latitude': latitude,
        'longitude': longitude,
        'responderId': responderId,
        'responderName': responderName,
        'responderRole': responderRole,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class Consultation {
  final String id;
  final List<String> participantIds;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String doctorRole;
  final String specialty;
  final String consultationReference;
  final String subject;
  final String status;
  final String lastMessage;
  final int? lastMessageAtMs;
  final int callDurationSec;
  final int feeNgn;
  final String paymentStatus;
  final int? createdAtMs;
  final int? updatedAtMs;

  const Consultation({
    this.id = '',
    this.participantIds = const [],
    this.patientId = '',
    this.patientName = '',
    this.doctorId = '',
    this.doctorName = '',
    this.doctorRole = 'DOCTOR',
    this.specialty = '',
    this.consultationReference = '',
    this.subject = '',
    this.status = 'ACTIVE',
    this.lastMessage = '',
    this.lastMessageAtMs,
    this.callDurationSec = 0,
    this.feeNgn = 0,
    this.paymentStatus = 'UNPAID',
    this.createdAtMs,
    this.updatedAtMs,
  });

  Consultation copyWith({
    String? lastMessage,
    int? lastMessageAtMs,
    String? paymentStatus,
    int? updatedAtMs,
  }) =>
      Consultation(
        id: id,
        participantIds: participantIds,
        patientId: patientId,
        patientName: patientName,
        doctorId: doctorId,
        doctorName: doctorName,
        doctorRole: doctorRole,
        specialty: specialty,
        consultationReference: consultationReference,
        subject: subject,
        status: status,
        lastMessage: lastMessage ?? this.lastMessage,
        lastMessageAtMs: lastMessageAtMs ?? this.lastMessageAtMs,
        callDurationSec: callDurationSec,
        feeNgn: feeNgn,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory Consultation.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      Consultation(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        participantIds: (m['participantIds'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        patientId: m['patientId'] as String? ?? '',
        patientName: m['patientName'] as String? ?? '',
        doctorId: m['doctorId'] as String? ?? '',
        doctorName: m['doctorName'] as String? ?? '',
        doctorRole: m['doctorRole'] as String? ?? 'DOCTOR',
        specialty: m['specialty'] as String? ?? '',
        consultationReference: m['consultationReference'] as String? ?? '',
        subject: m['subject'] as String? ?? '',
        status: m['status'] as String? ?? 'ACTIVE',
        lastMessage: m['lastMessage'] as String? ?? '',
        lastMessageAtMs: _toMs(m['lastMessageAt'] ?? m['lastMessageAtMs']),
        callDurationSec: _toInt(m['callDurationSec']),
        feeNgn: _toInt(m['feeNgn']),
        paymentStatus: m['paymentStatus'] as String? ?? 'UNPAID',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'participantIds': participantIds,
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorRole': doctorRole,
        'specialty': specialty,
        'consultationReference': consultationReference,
        'subject': subject,
        'status': status,
        'lastMessage': lastMessage,
        'lastMessageAtMs': lastMessageAtMs,
        'callDurationSec': callDurationSec,
        'feeNgn': feeNgn,
        'paymentStatus': paymentStatus,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class ConsultationMessage {
  final String id;
  final List<String> participantIds;
  final String senderId;
  final String senderRole;
  final String senderName;
  final String body;
  final String messageType;
  final bool encrypted;
  final String? callType;
  final String? callStatus;
  final int? callDurationSec;
  final String? attachmentName;
  final String? attachmentMimeType;
  final int? attachmentSizeBytes;
  final String? attachmentBase64;
  final int? audioDurationSec;
  final int? createdAtMs;

  const ConsultationMessage({
    this.id = '',
    this.participantIds = const [],
    this.senderId = '',
    this.senderRole = 'PATIENT',
    this.senderName = '',
    this.body = '',
    this.messageType = 'TEXT',
    this.encrypted = false,
    this.callType,
    this.callStatus,
    this.callDurationSec,
    this.attachmentName,
    this.attachmentMimeType,
    this.attachmentSizeBytes,
    this.attachmentBase64,
    this.audioDurationSec,
    this.createdAtMs,
  });

  factory ConsultationMessage.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      ConsultationMessage(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        participantIds: (m['participantIds'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        senderId: m['senderId'] as String? ?? '',
        senderRole: m['senderRole'] as String? ?? 'PATIENT',
        senderName: m['senderName'] as String? ?? '',
        body: m['body'] as String? ?? '',
        messageType: m['messageType'] as String? ?? 'TEXT',
        encrypted: m['encrypted'] as bool? ?? false,
        callType: m['callType'] as String?,
        callStatus: m['callStatus'] as String?,
        callDurationSec: m['callDurationSec'] == null ? null : _toInt(m['callDurationSec']),
        attachmentName: m['attachmentName'] as String?,
        attachmentMimeType: m['attachmentMimeType'] as String?,
        attachmentSizeBytes:
            m['attachmentSizeBytes'] == null ? null : _toInt(m['attachmentSizeBytes']),
        attachmentBase64: m['attachmentBase64'] as String?,
        audioDurationSec:
            m['audioDurationSec'] == null ? null : _toInt(m['audioDurationSec']),
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'participantIds': participantIds,
        'senderId': senderId,
        'senderRole': senderRole,
        'senderName': senderName,
        'body': body,
        'messageType': messageType,
        'encrypted': encrypted,
        if (callType != null) 'callType': callType,
        if (callStatus != null) 'callStatus': callStatus,
        if (callDurationSec != null) 'callDurationSec': callDurationSec,
        if (attachmentName != null) 'attachmentName': attachmentName,
        if (attachmentMimeType != null) 'attachmentMimeType': attachmentMimeType,
        if (attachmentSizeBytes != null) 'attachmentSizeBytes': attachmentSizeBytes,
        if (attachmentBase64 != null) 'attachmentBase64': attachmentBase64,
        if (audioDurationSec != null) 'audioDurationSec': audioDurationSec,
        'createdAtMs': createdAtMs,
      };
}

class CallSignal {
  final String signalId;
  final String consultationId;
  final String senderId;
  final String recipientId;
  final String type;
  final String callType;
  final String callerName;
  final String payloadJson;
  final int createdAtMs;

  const CallSignal({
    this.signalId = '',
    this.consultationId = '',
    this.senderId = '',
    this.recipientId = '',
    this.type = '',
    this.callType = 'AUDIO',
    this.callerName = '',
    this.payloadJson = '',
    this.createdAtMs = 0,
  });

  factory CallSignal.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      CallSignal(
        signalId: id.isNotEmpty ? id : (m['signalId'] as String? ?? ''),
        consultationId: m['consultationId'] as String? ?? '',
        senderId: m['senderId'] as String? ?? '',
        recipientId: m['recipientId'] as String? ?? '',
        type: m['type'] as String? ?? '',
        callType: m['callType'] as String? ?? 'AUDIO',
        callerName: m['callerName'] as String? ?? '',
        payloadJson: m['payloadJson'] as String? ?? '',
        createdAtMs: _toInt(m['createdAtMs']),
      );
}

class IncomingCall {
  final String signalId;
  final String consultationId;
  final String fromUid;
  final String callerName;
  final String callType;
  final String offerJson;

  const IncomingCall({
    required this.signalId,
    required this.consultationId,
    required this.fromUid,
    required this.callerName,
    required this.callType,
    required this.offerJson,
  });
}

class PatientRecord {
  final String id;
  final String ownerId;
  final String fullName;
  final int age;
  final String gender;
  final String village;
  final String phone;
  final String bloodGroup;
  final String medicalHistory;
  final String allergies;
  final bool consentGiven;
  final int? createdAtMs;

  const PatientRecord({
    this.id = '',
    this.ownerId = '',
    this.fullName = '',
    this.age = 0,
    this.gender = 'OTHER',
    this.village = '',
    this.phone = '',
    this.bloodGroup = '',
    this.medicalHistory = '',
    this.allergies = '',
    this.consentGiven = false,
    this.createdAtMs,
  });

  factory PatientRecord.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      PatientRecord(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        ownerId: m['ownerId'] as String? ?? '',
        fullName: m['fullName'] as String? ?? '',
        age: _toInt(m['age']),
        gender: m['gender'] as String? ?? 'OTHER',
        village: m['village'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        bloodGroup: m['bloodGroup'] as String? ?? '',
        medicalHistory: m['medicalHistory'] as String? ?? '',
        allergies: m['allergies'] as String? ?? '',
        consentGiven: m['consentGiven'] as bool? ?? false,
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'fullName': fullName,
        'age': age,
        'gender': gender,
        'village': village,
        'phone': phone,
        'bloodGroup': bloodGroup,
        'medicalHistory': medicalHistory,
        'allergies': allergies,
        'consentGiven': consentGiven,
        'createdAtMs': createdAtMs,
      };
}

class ClinicalCase {
  final String id;
  final String ownerId;
  final List<String> participantIds;
  final String caseCode;
  final String patientName;
  final String patientId;
  final String symptoms;
  final String symptomDuration;
  final String priority;
  final String status;
  final String clinicLocation;
  final String assignedDoctorId;
  final String assignedDoctorName;
  final int? systolicBp;
  final int? diastolicBp;
  final int? heartRate;
  final double? temperatureC;
  final int? spo2;
  final String notes;
  final String prescriptions;
  final String recommendations;
  final int? createdAtMs;
  final int? updatedAtMs;

  const ClinicalCase({
    this.id = '',
    this.ownerId = '',
    this.participantIds = const [],
    this.caseCode = '',
    this.patientName = '',
    this.patientId = '',
    this.symptoms = '',
    this.symptomDuration = '',
    this.priority = 'MEDIUM',
    this.status = 'OPEN',
    this.clinicLocation = '',
    this.assignedDoctorId = '',
    this.assignedDoctorName = '',
    this.systolicBp,
    this.diastolicBp,
    this.heartRate,
    this.temperatureC,
    this.spo2,
    this.notes = '',
    this.prescriptions = '',
    this.recommendations = '',
    this.createdAtMs,
    this.updatedAtMs,
  });

  ClinicalCase copyWith({
    String? status,
    String? notes,
    String? prescriptions,
    int? updatedAtMs,
  }) =>
      ClinicalCase(
        id: id,
        ownerId: ownerId,
        participantIds: participantIds,
        caseCode: caseCode,
        patientName: patientName,
        patientId: patientId,
        symptoms: symptoms,
        symptomDuration: symptomDuration,
        priority: priority,
        status: status ?? this.status,
        clinicLocation: clinicLocation,
        assignedDoctorId: assignedDoctorId,
        assignedDoctorName: assignedDoctorName,
        systolicBp: systolicBp,
        diastolicBp: diastolicBp,
        heartRate: heartRate,
        temperatureC: temperatureC,
        spo2: spo2,
        notes: notes ?? this.notes,
        prescriptions: prescriptions ?? this.prescriptions,
        recommendations: recommendations,
        createdAtMs: createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  factory ClinicalCase.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      ClinicalCase(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        ownerId: m['ownerId'] as String? ?? '',
        participantIds: (m['participantIds'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        caseCode: m['caseCode'] as String? ?? '',
        patientName: m['patientName'] as String? ?? '',
        patientId: m['patientId'] as String? ?? '',
        symptoms: m['symptoms'] as String? ?? '',
        symptomDuration: m['symptomDuration'] as String? ?? '',
        priority: m['priority'] as String? ?? 'MEDIUM',
        status: m['status'] as String? ?? 'OPEN',
        clinicLocation: m['clinicLocation'] as String? ?? '',
        assignedDoctorId: m['assignedDoctorId'] as String? ?? '',
        assignedDoctorName: m['assignedDoctorName'] as String? ?? '',
        systolicBp: m['systolicBp'] == null ? null : _toInt(m['systolicBp']),
        diastolicBp: m['diastolicBp'] == null ? null : _toInt(m['diastolicBp']),
        heartRate: m['heartRate'] == null ? null : _toInt(m['heartRate']),
        temperatureC: _toDoubleOrNull(m['temperatureC']),
        spo2: m['spo2'] == null ? null : _toInt(m['spo2']),
        notes: m['notes'] as String? ?? '',
        prescriptions: m['prescriptions'] as String? ?? '',
        recommendations: m['recommendations'] as String? ?? '',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
        updatedAtMs: _toMs(m['updatedAt'] ?? m['updatedAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'participantIds': participantIds,
        'caseCode': caseCode,
        'patientName': patientName,
        'patientId': patientId,
        'symptoms': symptoms,
        'symptomDuration': symptomDuration,
        'priority': priority,
        'status': status,
        'clinicLocation': clinicLocation,
        'assignedDoctorId': assignedDoctorId,
        'assignedDoctorName': assignedDoctorName,
        if (systolicBp != null) 'systolicBp': systolicBp,
        if (diastolicBp != null) 'diastolicBp': diastolicBp,
        if (heartRate != null) 'heartRate': heartRate,
        if (temperatureC != null) 'temperatureC': temperatureC,
        if (spo2 != null) 'spo2': spo2,
        'notes': notes,
        'prescriptions': prescriptions,
        'recommendations': recommendations,
        'createdAtMs': createdAtMs,
        'updatedAtMs': updatedAtMs,
      };
}

class PaymentRecord {
  final String id;
  final List<String> participantIds;
  final String payerId;
  final String payerName;
  final String providerId;
  final String providerName;
  final String? institutionId;
  final String? consultationId;
  final String paymentReference;
  final String serviceType;
  final String serviceName;
  final int amountNgn;
  final String currency;
  final String paymentMethod;
  final String insuranceRef;
  final String status;
  final String note;
  final int? createdAtMs;

  const PaymentRecord({
    this.id = '',
    this.participantIds = const [],
    this.payerId = '',
    this.payerName = '',
    this.providerId = '',
    this.providerName = '',
    this.institutionId,
    this.consultationId,
    this.paymentReference = '',
    this.serviceType = 'CONSULTATION',
    this.serviceName = '',
    this.amountNgn = 0,
    this.currency = 'NGN',
    this.paymentMethod = 'PAYSTACK',
    this.insuranceRef = '',
    this.status = 'PAID',
    this.note = '',
    this.createdAtMs,
  });

  factory PaymentRecord.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      PaymentRecord(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        participantIds: (m['participantIds'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        payerId: m['payerId'] as String? ?? '',
        payerName: m['payerName'] as String? ?? '',
        providerId: m['providerId'] as String? ?? '',
        providerName: m['providerName'] as String? ?? '',
        institutionId: m['institutionId'] as String?,
        consultationId: m['consultationId'] as String?,
        paymentReference: m['paymentReference'] as String? ?? '',
        serviceType: m['serviceType'] as String? ?? 'CONSULTATION',
        serviceName: m['serviceName'] as String? ?? '',
        amountNgn: _toInt(m['amountNgn']),
        currency: m['currency'] as String? ?? 'NGN',
        paymentMethod: m['paymentMethod'] as String? ?? 'PAYSTACK',
        insuranceRef: m['insuranceRef'] as String? ?? '',
        status: m['status'] as String? ?? 'PAID',
        note: m['note'] as String? ?? '',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'participantIds': participantIds,
        'payerId': payerId,
        'payerName': payerName,
        'providerId': providerId,
        'providerName': providerName,
        if (institutionId != null) 'institutionId': institutionId,
        if (consultationId != null) 'consultationId': consultationId,
        'paymentReference': paymentReference,
        'serviceType': serviceType,
        'serviceName': serviceName,
        'amountNgn': amountNgn,
        'currency': currency,
        'paymentMethod': paymentMethod,
        'insuranceRef': insuranceRef,
        'status': status,
        'note': note,
        'createdAtMs': createdAtMs,
      };
}

class ComplaintTicket {
  final String id;
  final String reporterId;
  final String reporterName;
  final String ticketCode;
  final String facilityName;
  final String category;
  final String severity;
  final String title;
  final String description;
  final String status;
  final String responseText;
  final int? createdAtMs;

  const ComplaintTicket({
    this.id = '',
    this.reporterId = '',
    this.reporterName = '',
    this.ticketCode = '',
    this.facilityName = '',
    this.category = 'OTHER',
    this.severity = 'MEDIUM',
    this.title = '',
    this.description = '',
    this.status = 'OPEN',
    this.responseText = '',
    this.createdAtMs,
  });

  ComplaintTicket copyWith({String? status, String? responseText}) =>
      ComplaintTicket(
        id: id,
        reporterId: reporterId,
        reporterName: reporterName,
        ticketCode: ticketCode,
        facilityName: facilityName,
        category: category,
        severity: severity,
        title: title,
        description: description,
        status: status ?? this.status,
        responseText: responseText ?? this.responseText,
        createdAtMs: createdAtMs,
      );

  factory ComplaintTicket.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      ComplaintTicket(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        reporterId: m['reporterId'] as String? ?? '',
        reporterName: m['reporterName'] as String? ?? '',
        ticketCode: m['ticketCode'] as String? ?? '',
        facilityName: m['facilityName'] as String? ?? '',
        category: m['category'] as String? ?? 'OTHER',
        severity: m['severity'] as String? ?? 'MEDIUM',
        title: m['title'] as String? ?? '',
        description: m['description'] as String? ?? '',
        status: m['status'] as String? ?? 'OPEN',
        responseText: m['responseText'] as String? ?? '',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'reporterId': reporterId,
        'reporterName': reporterName,
        'ticketCode': ticketCode,
        'facilityName': facilityName,
        'category': category,
        'severity': severity,
        'title': title,
        'description': description,
        'status': status,
        'responseText': responseText,
        'createdAtMs': createdAtMs,
      };
}

class NotificationItem {
  final String id;
  final String recipientId;
  final String senderId;
  final String caseId;
  final String caseReference;
  final String title;
  final String body;
  final String category;
  final bool readFlag;
  final int? createdAtMs;

  const NotificationItem({
    this.id = '',
    this.recipientId = '',
    this.senderId = '',
    this.caseId = '',
    this.caseReference = '',
    this.title = '',
    this.body = '',
    this.category = 'SYSTEM',
    this.readFlag = false,
    this.createdAtMs,
  });

  NotificationItem copyWith({bool? readFlag}) => NotificationItem(
        id: id,
        recipientId: recipientId,
        senderId: senderId,
        caseId: caseId,
        caseReference: caseReference,
        title: title,
        body: body,
        category: category,
        readFlag: readFlag ?? this.readFlag,
        createdAtMs: createdAtMs,
      );

  factory NotificationItem.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      NotificationItem(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        recipientId: m['recipientId'] as String? ?? '',
        senderId: m['senderId'] as String? ?? '',
        caseId: m['caseId'] as String? ?? '',
        caseReference: m['caseReference'] as String? ?? '',
        title: m['title'] as String? ?? '',
        body: m['body'] as String? ?? '',
        category: m['category'] as String? ?? 'SYSTEM',
        readFlag: m['readFlag'] as bool? ?? false,
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'recipientId': recipientId,
        'senderId': senderId,
        'caseId': caseId,
        'caseReference': caseReference,
        'title': title,
        'body': body,
        'category': category,
        'readFlag': readFlag,
        'createdAtMs': createdAtMs,
      };
}

class SubscriptionRecord {
  final String id;
  final String userId;
  final String userName;
  final String planId;
  final String planLabel;
  final int durationDays;
  final int amountNgn;
  final String paystackRef;
  final String paymentMode;
  final String status;
  final int startsAtMs;
  final int expiresAtMs;
  final int? createdAtMs;

  const SubscriptionRecord({
    this.id = '',
    this.userId = '',
    this.userName = '',
    this.planId = 'MONTHLY',
    this.planLabel = '1 Month Access',
    this.durationDays = 30,
    this.amountNgn = 10000,
    this.paystackRef = '',
    this.paymentMode = 'PAYSTACK',
    this.status = 'ACTIVE',
    this.startsAtMs = 0,
    this.expiresAtMs = 0,
    this.createdAtMs,
  });

  factory SubscriptionRecord.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      SubscriptionRecord(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? '',
        userName: m['userName'] as String? ?? '',
        planId: m['planId'] as String? ?? 'MONTHLY',
        planLabel: m['planLabel'] as String? ?? '1 Month Access',
        durationDays: _toInt(m['durationDays'], 30),
        amountNgn: _toInt(m['amountNgn'], 10000),
        paystackRef: m['paystackRef'] as String? ?? '',
        paymentMode: m['paymentMode'] as String? ?? 'PAYSTACK',
        status: m['status'] as String? ?? 'ACTIVE',
        startsAtMs: _toInt(m['startsAtMs']),
        expiresAtMs: _toInt(m['expiresAtMs']),
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'planId': planId,
        'planLabel': planLabel,
        'durationDays': durationDays,
        'amountNgn': amountNgn,
        'paystackRef': paystackRef,
        'paymentMode': paymentMode,
        'status': status,
        'startsAtMs': startsAtMs,
        'expiresAtMs': expiresAtMs,
        'createdAtMs': createdAtMs,
      };
}

class WalletAccount {
  final String id;
  final String userId;
  final String ownerName;
  final String ownerRole;
  final int balanceNgn;
  final int pendingWithdrawalNgn;
  final int totalEarnedNgn;
  final int totalWithdrawnNgn;
  final String bankName;
  final String accountNumber;
  final String accountName;

  const WalletAccount({
    this.id = '',
    this.userId = '',
    this.ownerName = '',
    this.ownerRole = 'DOCTOR',
    this.balanceNgn = 0,
    this.pendingWithdrawalNgn = 0,
    this.totalEarnedNgn = 0,
    this.totalWithdrawnNgn = 0,
    this.bankName = '',
    this.accountNumber = '',
    this.accountName = '',
  });

  WalletAccount copyWith({
    int? balanceNgn,
    int? pendingWithdrawalNgn,
    int? totalEarnedNgn,
    int? totalWithdrawnNgn,
    String? bankName,
    String? accountNumber,
    String? accountName,
  }) =>
      WalletAccount(
        id: id,
        userId: userId,
        ownerName: ownerName,
        ownerRole: ownerRole,
        balanceNgn: balanceNgn ?? this.balanceNgn,
        pendingWithdrawalNgn: pendingWithdrawalNgn ?? this.pendingWithdrawalNgn,
        totalEarnedNgn: totalEarnedNgn ?? this.totalEarnedNgn,
        totalWithdrawnNgn: totalWithdrawnNgn ?? this.totalWithdrawnNgn,
        bankName: bankName ?? this.bankName,
        accountNumber: accountNumber ?? this.accountNumber,
        accountName: accountName ?? this.accountName,
      );

  factory WalletAccount.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      WalletAccount(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? id,
        ownerName: m['ownerName'] as String? ?? '',
        ownerRole: m['ownerRole'] as String? ?? 'DOCTOR',
        balanceNgn: _toInt(m['balanceNgn']),
        pendingWithdrawalNgn: _toInt(m['pendingWithdrawalNgn']),
        totalEarnedNgn: _toInt(m['totalEarnedNgn']),
        totalWithdrawnNgn: _toInt(m['totalWithdrawnNgn']),
        bankName: m['bankName'] as String? ?? '',
        accountNumber: m['accountNumber'] as String? ?? '',
        accountName: m['accountName'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'ownerName': ownerName,
        'ownerRole': ownerRole,
        'balanceNgn': balanceNgn,
        'pendingWithdrawalNgn': pendingWithdrawalNgn,
        'totalEarnedNgn': totalEarnedNgn,
        'totalWithdrawnNgn': totalWithdrawnNgn,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
      };
}

class WithdrawalRequest {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final int amountNgn;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String reference;
  final String status;
  final String adminNote;
  final String processedBy;
  final int? createdAtMs;

  const WithdrawalRequest({
    this.id = '',
    this.userId = '',
    this.userName = '',
    this.userRole = 'DOCTOR',
    this.amountNgn = 0,
    this.bankName = '',
    this.accountNumber = '',
    this.accountName = '',
    this.reference = '',
    this.status = 'PENDING',
    this.adminNote = '',
    this.processedBy = '',
    this.createdAtMs,
  });

  WithdrawalRequest copyWith({
    String? status,
    String? adminNote,
    String? processedBy,
  }) =>
      WithdrawalRequest(
        id: id,
        userId: userId,
        userName: userName,
        userRole: userRole,
        amountNgn: amountNgn,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
        reference: reference,
        status: status ?? this.status,
        adminNote: adminNote ?? this.adminNote,
        processedBy: processedBy ?? this.processedBy,
        createdAtMs: createdAtMs,
      );

  factory WithdrawalRequest.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      WithdrawalRequest(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? '',
        userName: m['userName'] as String? ?? '',
        userRole: m['userRole'] as String? ?? 'DOCTOR',
        amountNgn: _toInt(m['amountNgn']),
        bankName: m['bankName'] as String? ?? '',
        accountNumber: m['accountNumber'] as String? ?? '',
        accountName: m['accountName'] as String? ?? '',
        reference: m['reference'] as String? ?? '',
        status: m['status'] as String? ?? 'PENDING',
        adminNote: m['adminNote'] as String? ?? '',
        processedBy: m['processedBy'] as String? ?? '',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'amountNgn': amountNgn,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
        'reference': reference,
        'status': status,
        'adminNote': adminNote,
        'processedBy': processedBy,
        'createdAtMs': createdAtMs,
      };
}

class VerificationDoc {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String docType;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String base64Data;
  final String status;
  final int? createdAtMs;

  const VerificationDoc({
    this.id = '',
    this.userId = '',
    this.userName = '',
    this.userRole = 'DOCTOR',
    this.docType = 'LICENSE',
    this.fileName = '',
    this.mimeType = '',
    this.sizeBytes = 0,
    this.base64Data = '',
    this.status = 'PENDING',
    this.createdAtMs,
  });

  VerificationDoc copyWith({String? status}) => VerificationDoc(
        id: id,
        userId: userId,
        userName: userName,
        userRole: userRole,
        docType: docType,
        fileName: fileName,
        mimeType: mimeType,
        sizeBytes: sizeBytes,
        base64Data: base64Data,
        status: status ?? this.status,
        createdAtMs: createdAtMs,
      );

  factory VerificationDoc.fromMap(Map<String, dynamic> m, {String id = ''}) =>
      VerificationDoc(
        id: id.isNotEmpty ? id : (m['id'] as String? ?? ''),
        userId: m['userId'] as String? ?? '',
        userName: m['userName'] as String? ?? '',
        userRole: m['userRole'] as String? ?? 'DOCTOR',
        docType: m['docType'] as String? ?? 'LICENSE',
        fileName: m['fileName'] as String? ?? '',
        mimeType: m['mimeType'] as String? ?? '',
        sizeBytes: _toInt(m['sizeBytes']),
        base64Data: m['base64Data'] as String? ?? '',
        status: m['status'] as String? ?? 'PENDING',
        createdAtMs: _toMs(m['createdAt'] ?? m['createdAtMs']),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'docType': docType,
        'fileName': fileName,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
        'base64Data': base64Data,
        'status': status,
        'createdAtMs': createdAtMs,
      };
}
