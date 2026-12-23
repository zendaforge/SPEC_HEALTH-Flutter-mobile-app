import 'spec_models.dart';

class SpecSeedData {
  SpecSeedData._();

  static int _now() => DateTime.now().millisecondsSinceEpoch;
  static int _minsAgo(int m) => _now() - m * 60 * 1000;
  static int _hoursAgo(int h) => _now() - h * 3600 * 1000;
  static int _daysAgo(int d) => _now() - d * 86400 * 1000;

  static List<UserProfile> users() => [
        UserProfile(
          id: 'doc_adaeze',
          userId: 'doc_adaeze',
          displayName: 'Dr. Adaeze Okonkwo',
          email: 'adaeze.okonkwo@spechealth.ng',
          phone: '+2348031122334',
          city: 'Lagos (Victoria Island)',
          clinicName: 'Island Specialist Medical Center',
          careRole: CareRole.specialist.wireName,
          specialty: 'Cardiology',
          licenseNumber: 'MDCN/R/41892',
          consultationFeeNgn: 20000,
          available: true,
          latitude: 6.4310,
          longitude: 3.4285,
          approvalStatus: 'APPROVED',
          licenceStatus: 'VERIFIED',
          bankName: 'Guaranty Trust Bank (GTBank)',
          accountNumber: '0123456789',
          accountName: 'Adaeze Okonkwo',
          roleConfirmed: true,
          createdAtMs: _daysAgo(14),
        ),
        UserProfile(
          id: 'doc_tunde',
          userId: 'doc_tunde',
          displayName: 'Dr. Tunde Bakare',
          email: 'tunde.bakare@spechealth.ng',
          phone: '+2348094455667',
          city: 'Lagos (Ikeja)',
          clinicName: 'Mainland General Clinic',
          careRole: CareRole.doctor.wireName,
          specialty: 'General Practice',
          licenseNumber: 'MDCN/R/55210',
          consultationFeeNgn: 10000,
          available: true,
          latitude: 6.5982,
          longitude: 3.3490,
          approvalStatus: 'APPROVED',
          licenceStatus: 'VERIFIED',
          roleConfirmed: true,
          createdAtMs: _daysAgo(12),
        ),
        UserProfile(
          id: 'nurse_amaka',
          userId: 'nurse_amaka',
          displayName: 'Nurse Amaka Nwosu',
          email: 'amaka.nwosu@spechealth.ng',
          phone: '+2348023344556',
          city: 'Lagos (Victoria Island)',
          clinicName: 'CareBridge Home Nursing',
          careRole: CareRole.nurse.wireName,
          specialty: 'Nursing Care',
          licenseNumber: 'NMCN/RN/90412',
          consultationFeeNgn: 7000,
          available: true,
          latitude: 6.4395,
          longitude: 3.4180,
          approvalStatus: 'APPROVED',
          licenceStatus: 'VERIFIED',
          roleConfirmed: true,
          createdAtMs: _daysAgo(10),
        ),
        UserProfile(
          id: 'pharm_yusuf',
          userId: 'pharm_yusuf',
          displayName: 'Pharm. Yusuf Ibrahim',
          email: 'yusuf.ibrahim@spechealth.ng',
          phone: '+2348056677889',
          city: 'Abuja (Wuse II)',
          clinicName: 'Capital Health Pharmacy',
          careRole: CareRole.pharmacist.wireName,
          specialty: 'Clinical Pharmacy',
          licenseNumber: 'PCN/18231',
          consultationFeeNgn: 5000,
          available: true,
          latitude: 9.0785,
          longitude: 7.4820,
          approvalStatus: 'APPROVED',
          licenceStatus: 'PENDING',
          roleConfirmed: true,
          createdAtMs: _daysAgo(6),
        ),
        UserProfile(
          id: 'lab_chidi',
          userId: 'lab_chidi',
          displayName: 'MLS Chidi Eze',
          email: 'chidi.eze@spechealth.ng',
          phone: '+2348078899001',
          city: 'Port Harcourt',
          clinicName: 'Crest Diagnostics Lab',
          careRole: CareRole.labScientist.wireName,
          specialty: 'Medical Laboratory Science',
          licenseNumber: 'MLSCN/77201',
          consultationFeeNgn: 8000,
          available: true,
          latitude: 4.8190,
          longitude: 7.0532,
          approvalStatus: 'APPROVED',
          licenceStatus: 'VERIFIED',
          roleConfirmed: true,
          createdAtMs: _daysAgo(8),
        ),
        UserProfile(
          id: 'para_segun',
          userId: 'para_segun',
          displayName: 'EMT Segun Adeyemi',
          email: 'segun.adeyemi@spechealth.ng',
          phone: '+2348061239876',
          city: 'Lagos (Victoria Island)',
          clinicName: 'RapidPulse EMS Dispatch',
          careRole: CareRole.paramedic.wireName,
          specialty: 'Emergency & Trauma',
          licenseNumber: 'EMS/NG/2049',
          consultationFeeNgn: 12000,
          available: true,
          latitude: 6.4252,
          longitude: 3.4310,
          approvalStatus: 'APPROVED',
          licenceStatus: 'VERIFIED',
          roleConfirmed: true,
          createdAtMs: _daysAgo(9),
        ),
      ];

  static List<DirectoryEntry> directory() => users()
      .map(
        (u) => DirectoryEntry(
          id: u.id,
          userId: u.userId,
          displayName: u.displayName,
          careRole: u.careRole,
          specialty: u.specialty,
          clinicName: u.clinicName,
          city: u.city,
          contactPhone: u.phone,
          licenseNumber: u.licenseNumber,
          licenceStatus: u.licenceStatus,
          approvalStatus: u.approvalStatus,
          consultationFeeNgn: u.consultationFeeNgn,
          available: u.available,
          latitude: u.latitude,
          longitude: u.longitude,
          bio: _bioFor(u.careRole),
          createdAtMs: u.createdAtMs,
        ),
      )
      .toList();

  static String _bioFor(String role) {
    switch (CareRole.fromRaw(role)) {
      case CareRole.specialist:
        return 'Board-certified cardiologist offering ECG review, hypertension management, and tele-consults.';
      case CareRole.doctor:
        return 'Experienced family & general physician for acute illness, chronic care, and prescriptions.';
      case CareRole.nurse:
        return 'Registered nurse specializing in home triage, wound care, and vitals monitoring.';
      case CareRole.pharmacist:
        return 'Clinical pharmacist for medication safety, dosage counseling, and drug interactions.';
      case CareRole.labScientist:
        return 'Diagnostic lab scientist reviewing blood panels, malaria tests, and metabolic markers.';
      case CareRole.paramedic:
        return '24/7 emergency responder equipped for urgent stabilization and hospital transfer.';
      default:
        return 'Verified SPEC_HEALTH care provider.';
    }
  }

  static List<Institution> institutions() => [
        Institution(
          id: 'inst_island_hosp',
          ownerId: 'doc_adaeze',
          name: 'Island Specialist Medical Center',
          institutionType: InstitutionType.hospital.wireName,
          licenseNumber: 'HEFAMAA/2024/1104',
          hotline: '+2348031122334',
          emergencyHotline: '112',
          city: 'Lagos (Victoria Island)',
          address: '14 Adeola Odeku St, Victoria Island',
          operatingHours: '24/7',
          servicesSummary: 'Cardiology, ICU, Maternity, CT/MRI, 24/7 Emergency Room',
          capacityNote: '12 ER beds open',
          acceptingEmergency: true,
          consultationFeeNgn: 15000,
          verificationStatus: 'VERIFIED',
          latitude: 6.4305,
          longitude: 3.4270,
          createdAtMs: _daysAgo(20),
        ),
        Institution(
          id: 'inst_crest_lab',
          ownerId: 'lab_chidi',
          name: 'Crest Diagnostics & Imaging Lab',
          institutionType: InstitutionType.diagnosticLab.wireName,
          licenseNumber: 'MLSCN/LAB/8821',
          hotline: '+2348078899001',
          emergencyHotline: '',
          city: 'Port Harcourt',
          address: '28 Aba Road, GRA Phase 2',
          operatingHours: '7am–9pm',
          servicesSummary: 'Full Blood Count, Malaria, Lipid Panel, Ultrasound & Digital X-Ray',
          capacityNote: 'Same-day results',
          acceptingEmergency: false,
          consultationFeeNgn: 12000,
          verificationStatus: 'VERIFIED',
          latitude: 4.8202,
          longitude: 7.0510,
          createdAtMs: _daysAgo(15),
        ),
        Institution(
          id: 'inst_capital_pharm',
          ownerId: 'pharm_yusuf',
          name: 'Capital Health Pharmacy',
          institutionType: InstitutionType.pharmacy.wireName,
          licenseNumber: 'PCN/PH/4412',
          hotline: '+2348056677889',
          emergencyHotline: '+2348056677000',
          city: 'Abuja (Wuse II)',
          address: '52 Aminu Kano Crescent',
          operatingHours: '24/7',
          servicesSummary: 'Prescription dispensing, vaccines, BP checks & drug counseling',
          capacityNote: 'Delivery in 30 mins',
          acceptingEmergency: true,
          consultationFeeNgn: 5000,
          verificationStatus: 'REGISTERED',
          latitude: 9.0790,
          longitude: 7.4810,
          createdAtMs: _daysAgo(11),
        ),
      ];

  static List<EmergencyAlert> emergencies() => [
        EmergencyAlert(
          id: 'emg_seed_1',
          requesterId: 'pat_seed_99',
          requesterName: 'Bola Ogunleye',
          category: EmergencyCategory.cardiac.wireName,
          severity: EmergencySeverity.high.wireName,
          status: EmergencyStatus.active.wireName,
          description: 'Sudden chest tightness and shortness of breath near Lekki Toll Gate.',
          contactPhone: '+2348091112233',
          city: 'Lagos (Victoria Island)',
          bloodGroup: 'A+',
          allergies: 'Penicillin',
          latitude: 6.4355,
          longitude: 3.4401,
          createdAtMs: _minsAgo(18),
        ),
      ];

  static List<PatientRecord> patients(String ownerId) => [
        PatientRecord(
          id: 'pat_1',
          ownerId: ownerId,
          fullName: 'Grace Okafor',
          age: 34,
          gender: 'FEMALE',
          village: 'Lagos (Ikeja)',
          phone: '+2348039988776',
          bloodGroup: 'O+',
          medicalHistory: 'Mild hypertension, controlled on amlodipine.',
          allergies: 'Sulfa drugs',
          consentGiven: true,
          createdAtMs: _daysAgo(5),
        ),
        PatientRecord(
          id: 'pat_2',
          ownerId: ownerId,
          fullName: 'Emeka Nnamdi',
          age: 42,
          gender: 'MALE',
          village: 'Lagos (Victoria Island)',
          phone: '+2348051234567',
          bloodGroup: 'B+',
          medicalHistory: 'Type 2 diabetes screening follow-up.',
          allergies: 'None known',
          consentGiven: true,
          createdAtMs: _daysAgo(3),
        ),
      ];

  static List<ClinicalCase> cases(String ownerId) => [
        ClinicalCase(
          id: 'case_1',
          ownerId: ownerId,
          participantIds: [ownerId, 'doc_adaeze'],
          caseCode: 'CASE-4012',
          patientName: 'Grace Okafor',
          symptoms: 'Intermittent headaches and elevated blood pressure readings.',
          symptomDuration: '3 days',
          priority: CasePriority.high.wireName,
          status: CaseStatus.inReview.wireName,
          clinicLocation: 'Lagos (Ikeja)',
          assignedDoctorId: 'doc_adaeze',
          assignedDoctorName: 'Dr. Adaeze Okonkwo',
          systolicBp: 152,
          diastolicBp: 94,
          heartRate: 84,
          temperatureC: 36.9,
          spo2: 98,
          notes: 'Monitor morning and evening BP log for 7 days.',
          prescriptions: 'Continue Amlodipine 5mg OD. Low-sodium diet.',
          createdAtMs: _daysAgo(2),
        ),
      ];

  static List<ComplaintTicket> complaints(String userId, String userName) => [
        ComplaintTicket(
          id: 'cmp_1',
          reporterId: userId,
          reporterName: userName,
          ticketCode: 'TKT-3109',
          facilityName: 'Mainland General Clinic',
          category: ComplaintCategory.technical.wireName,
          severity: CasePriority.low.wireName,
          title: 'Echo during video call',
          description: 'Minor audio echo when switching from earpiece to speaker.',
          status: ComplaintStatus.open.wireName,
          createdAtMs: _hoursAgo(14),
        ),
      ];

  static List<NotificationItem> notifications(String userId) => [
        NotificationItem(
          id: 'notif_1',
          recipientId: userId,
          title: 'Welcome to SPEC_HEALTH',
          body: 'Find nearby verified doctors, nurses, labs, pharmacies & 24/7 emergency responders.',
          category: 'SYSTEM',
          readFlag: false,
          createdAtMs: _minsAgo(5),
        ),
        NotificationItem(
          id: 'notif_2',
          recipientId: userId,
          title: 'Nearby Practitioners Online',
          body: '6 verified clinicians and 3 healthcare facilities are active near you.',
          category: 'MATCH',
          readFlag: false,
          createdAtMs: _minsAgo(2),
        ),
      ];

  static List<WithdrawalRequest> withdrawals() => [
        WithdrawalRequest(
          id: 'wdr_seed_1',
          userId: 'doc_adaeze',
          userName: 'Dr. Adaeze Okonkwo',
          userRole: CareRole.specialist.wireName,
          amountNgn: 45000,
          bankName: 'Guaranty Trust Bank (GTBank)',
          accountNumber: '0123456789',
          accountName: 'Adaeze Okonkwo',
          reference: 'WDR-908211',
          status: WithdrawalStatus.pending.wireName,
          createdAtMs: _hoursAgo(5),
        ),
      ];
}
