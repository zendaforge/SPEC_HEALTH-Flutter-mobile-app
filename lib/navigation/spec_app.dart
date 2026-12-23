import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/spec_auth_service.dart';
import '../components/spec_components.dart';
import '../data/firestore_spec_repository.dart';
import '../data/local_spec_repository.dart';
import '../data/spec_models.dart';
import '../data/spec_repository.dart';
import '../screens/admin_console_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/case_detail_screen.dart';
import '../screens/cases_screen.dart';
import '../screens/complaints_screen.dart';
import '../screens/consultation_chat_screen.dart';
import '../screens/consultations_screen.dart';
import '../screens/discover_screen.dart';
import '../screens/emergency_screen.dart';
import '../screens/home_dashboard_screen.dart';
import '../screens/hub_screen.dart';
import '../screens/institution_register_sheet.dart';
import '../screens/live_call_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/payments_screen.dart';
import '../screens/paystack_checkout_sheet.dart';
import '../screens/profile_plans_screen.dart';
import '../screens/role_onboarding_screen.dart';
import '../screens/subscription_screen.dart';
import '../screens/wallet_screen.dart';
import '../viewmodel/spec_view_model.dart';

sealed class _SpecSubScreen {
  const _SpecSubScreen();
}

class _ChatSub extends _SpecSubScreen {
  final Consultation consultation;
  const _ChatSub(this.consultation);
}

class _CasesSub extends _SpecSubScreen {
  const _CasesSub();
}

class _CaseDetailSub extends _SpecSubScreen {
  final ClinicalCase clinicalCase;
  const _CaseDetailSub(this.clinicalCase);
}

class _PaymentsSub extends _SpecSubScreen {
  const _PaymentsSub();
}

class _ComplaintsSub extends _SpecSubScreen {
  const _ComplaintsSub();
}

class _NotificationsSub extends _SpecSubScreen {
  const _NotificationsSub();
}

class _ProfileSub extends _SpecSubScreen {
  const _ProfileSub();
}

class _EditRoleSub extends _SpecSubScreen {
  const _EditRoleSub();
}

class _SubscriptionsSub extends _SpecSubScreen {
  const _SubscriptionsSub();
}

class _WalletSub extends _SpecSubScreen {
  const _WalletSub();
}

class _AdminSub extends _SpecSubScreen {
  const _AdminSub();
}

class SpecRoot extends StatefulWidget {
  const SpecRoot({super.key});

  @override
  State<SpecRoot> createState() => _SpecRootState();
}

class _SpecRootState extends State<SpecRoot> {
  bool _openAdminOnEntry = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<SpecAuthService>();
    if (!auth.initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final user = auth.currentUser;
    if (user == null) {
      return AuthScreen(
        onAuthSuccess: (requestedAdmin) {
          setState(() => _openAdminOnEntry = requestedAdmin);
        },
      );
    }

    return _SpecAuthenticatedHost(
      key: ValueKey('${user.uid}_${user.isDemo}'),
      user: user,
      preferredRole: auth.preferredRole,
      initialOpenAdmin: _openAdminOnEntry,
      onAdminEntryHandled: () {
        if (_openAdminOnEntry) {
          setState(() => _openAdminOnEntry = false);
        }
      },
    );
  }
}

class _SpecAuthenticatedHost extends StatefulWidget {
  final SpecAuthUser user;
  final CareRole preferredRole;
  final bool initialOpenAdmin;
  final VoidCallback onAdminEntryHandled;

  const _SpecAuthenticatedHost({
    super.key,
    required this.user,
    required this.preferredRole,
    required this.initialOpenAdmin,
    required this.onAdminEntryHandled,
  });

  @override
  State<_SpecAuthenticatedHost> createState() => _SpecAuthenticatedHostState();
}

class _SpecAuthenticatedHostState extends State<_SpecAuthenticatedHost> {
  SpecViewModel? _vm;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    SpecRepository repo;
    if (!widget.user.isDemo) {
      repo = FirestoreSpecRepository();
    } else {
      final local = LocalSpecRepository();
      await local.seedSessionUserIfMissing(widget.user, widget.preferredRole);
      repo = local;
    }

    final vm = SpecViewModel(
      repository: repo,
      currentUserId: widget.user.uid,
      initialDisplayName: widget.user.displayName,
      initialEmail: widget.user.email,
      onToast: (msg) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(msg)));
      },
    );

    if (!mounted) {
      vm.dispose();
      return;
    }
    setState(() {
      _vm = vm;
      _initializing = false;
    });
  }

  @override
  void dispose() {
    _vm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing || _vm == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return ChangeNotifierProvider<SpecViewModel>.value(
      value: _vm!,
      child: _SpecAppShell(
        initialOpenAdmin: widget.initialOpenAdmin,
        onAdminEntryHandled: widget.onAdminEntryHandled,
      ),
    );
  }
}

class _SpecAppShell extends StatefulWidget {
  final bool initialOpenAdmin;
  final VoidCallback onAdminEntryHandled;

  const _SpecAppShell({
    required this.initialOpenAdmin,
    required this.onAdminEntryHandled,
  });

  @override
  State<_SpecAppShell> createState() => _SpecAppShellState();
}

class _SpecAppShellState extends State<_SpecAppShell> {
  int _selectedTab = 0;
  _SpecSubScreen? _subScreen;
  bool _adminEntryConsumed = false;

  void _ensureSubscribedOrRedirect(SpecViewModel vm, VoidCallback onAllowed) {
    if (vm.hasActiveSubscription || vm.isAdmin) {
      onAllowed();
    } else {
      vm.emitMessage('Choose a consultation plan to chat, call, or video call.');
      setState(() => _subScreen = const _SubscriptionsSub());
    }
  }

  void _openRegisterInstitution(SpecViewModel vm, UserProfile effectiveProfile) {
    showInstitutionRegisterSheet(
      context: context,
      defaultCity: effectiveProfile.city,
      defaultLat: effectiveProfile.latitude,
      defaultLng: effectiveProfile.longitude,
      onSubmit: ({
        required name,
        required type,
        required licenseNumber,
        required hotline,
        required emergencyHotline,
        required city,
        required address,
        required operatingHours,
        required servicesSummary,
        required capacityNote,
        required acceptingEmergency,
        required consultationFeeNgn,
        required latitude,
        required longitude,
      }) =>
          vm.registerInstitution(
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
      ),
    );
  }

  void _openPaymentSheet(
    SpecViewModel vm,
    UserProfile effectiveProfile, {
    required String providerId,
    required String providerName,
    String? institutionId,
    Consultation? consultation,
    required int amountNgn,
    required String serviceName,
  }) {
    showPaystackCheckoutSheet(
      context: context,
      title: serviceName,
      subtitle: 'Pay $providerName via Paystack',
      email: effectiveProfile.email,
      amountNgn: amountNgn > 0 ? amountNgn : 10000,
      creditsProviderWallet: true,
      onPaymentSuccess: (ref, mode) {
        vm.recordServicePayment(
          providerId: providerId,
          providerName: providerName,
          institutionId: institutionId,
          consultation: consultation,
          serviceType: 'TREATMENT_SERVICE',
          serviceName: serviceName,
          amountNgn: amountNgn > 0 ? amountNgn : 10000,
          method: PaymentMethod.paystack,
          insuranceRef: ref,
          note: 'Gateway: $mode',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SpecViewModel>();
    final auth = context.read<SpecAuthService>();

    if (!vm.profileLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.initialOpenAdmin && !_adminEntryConsumed) {
      _adminEntryConsumed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (vm.isAdmin) {
          setState(() => _subScreen = const _AdminSub());
        } else {
          vm.emitMessage('This account does not have administrator access.');
        }
        widget.onAdminEntryHandled();
      });
    }

    final loaded = vm.profile;
    if (loaded == null || !loaded.roleConfirmed) {
      return RoleOnboardingScreen(
        initialName: loaded?.displayName.isNotEmpty == true
            ? loaded!.displayName
            : vm.initialDisplayName,
        initialProfile: loaded,
        verificationDocs: vm.verificationDocs,
        onUploadDoc: vm.uploadVerificationDoc,
        onDeleteDoc: vm.deleteVerificationDoc,
        onNotify: vm.emitMessage,
        onSave: ({
          required displayName,
          required phone,
          required city,
          required address,
          required clinicName,
          required role,
          required specialty,
          required licenseNumber,
          required consultationFeeNgn,
          required available,
          required latitude,
          required longitude,
          required bio,
          required bankName,
          required accountNumber,
          required accountName,
          required photoBase64,
        }) =>
            vm.saveProfile(
          displayName: displayName,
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
        ),
      );
    }

    final effectiveProfile = loaded;

    if (vm.activeCall != null) {
      return LiveCallScreen(
        session: vm.activeCall!,
        callSignals: vm.callSignals,
        onPublishSignal: vm.sendCallSignal,
        onEndCall: (dur, outcome) => vm.endActiveCall(dur, status: outcome),
      );
    }

    Widget bodyContent;
    final sub = _subScreen;
    if (sub != null) {
      bodyContent = _buildSubScreen(sub, vm, auth, effectiveProfile);
    } else {
      bodyContent = _buildMainShell(vm, auth, effectiveProfile);
    }

    return Stack(
      children: [
        bodyContent,
        if (vm.incomingCall != null)
          Positioned.fill(
            child: IncomingCallOverlay(
              incoming: vm.incomingCall!,
              onAccept: () => vm.acceptIncomingCall(vm.incomingCall!),
              onDecline: () => vm.rejectIncomingCall(vm.incomingCall!),
            ),
          ),
      ],
    );
  }

  Widget _buildSubScreen(
    _SpecSubScreen sub,
    SpecViewModel vm,
    SpecAuthService auth,
    UserProfile effectiveProfile,
  ) {
    switch (sub) {
      case _ChatSub():
        vm.startWatchingMessages(sub.consultation);
        final room = vm.consultations.firstWhere(
          (c) => c.id == sub.consultation.id,
          orElse: () => sub.consultation,
        );
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: ConsultationChatScreen(
            consultation: room,
            currentUserId: vm.currentUserId,
            messages: vm.messages,
            loading: vm.messagesLoading,
            onBack: () => setState(() => _subScreen = null),
            onSendMessage: (body, type) => vm.sendChatMessage(room, body, type),
            onSendAttachment: (type, name, mime, size, b64, {audioDurationSec}) =>
                vm.sendAttachmentMessage(
              room,
              type,
              name,
              mime,
              size,
              b64,
              audioDurationSec: audioDurationSec,
            ),
            onStartAudioCall: () => vm.startOutgoingCall(room, CallMode.audio),
            onStartVideoCall: () => vm.startOutgoingCall(room, CallMode.video),
            onOpenPayment: () {
              final isDoc = room.doctorId == vm.currentUserId;
              _openPaymentSheet(
                vm,
                effectiveProfile,
                providerId: isDoc ? room.patientId : room.doctorId,
                providerName: isDoc ? room.patientName : room.doctorName,
                consultation: room,
                amountNgn: room.feeNgn > 0 ? room.feeNgn : 10000,
                serviceName: 'Treatment & Service (${room.doctorName})',
              );
            },
            onNotify: vm.emitMessage,
          ),
        );

      case _CasesSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: CasesScreen(
            cases: vm.cases,
            patients: vm.patients,
            practitioners: vm.directory
                .where((d) =>
                    d.userId != vm.currentUserId &&
                    CareRole.fromRaw(d.careRole).isPractitioner)
                .toList(),
            defaultCity: effectiveProfile.city,
            onBack: () => setState(() => _subScreen = null),
            onOpenCase: (c) => setState(() => _subScreen = _CaseDetailSub(c)),
            onAddCase: vm.addCase,
            onAddPatient: vm.addPatient,
          ),
        );

      case _CaseDetailSub():
        final liveCase = vm.cases.firstWhere(
          (c) => c.id == sub.clinicalCase.id,
          orElse: () => sub.clinicalCase,
        );
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = const _CasesSub());
          },
          child: CaseDetailScreen(
            clinicalCase: liveCase,
            onBack: () => setState(() => _subScreen = const _CasesSub()),
            onSave: (st, notes, rx) {
              vm.updateCaseNotes(liveCase.id, st, notes, rx);
              setState(() => _subScreen = const _CasesSub());
            },
          ),
        );

      case _PaymentsSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: PaymentsScreen(
            currentUserId: vm.currentUserId,
            payments: vm.payments,
            onBack: () => setState(() => _subScreen = null),
            onNewPayment: () {
              final firstDoc = vm.directory
                  .where((d) =>
                      d.userId != vm.currentUserId &&
                      CareRole.fromRaw(d.careRole).isPractitioner)
                  .firstOrNull;
              _openPaymentSheet(
                vm,
                effectiveProfile,
                providerId: firstDoc?.userId ?? vm.currentUserId,
                providerName:
                    firstDoc?.displayName ?? 'SPEC_HEALTH Care Network',
                amountNgn: firstDoc?.consultationFeeNgn ?? 10000,
                serviceName: 'Personal Medical Service',
              );
            },
          ),
        );

      case _ComplaintsSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: ComplaintsScreen(
            tickets: vm.complaints,
            onBack: () => setState(() => _subScreen = null),
            onSubmit: vm.submitComplaint,
          ),
        );

      case _NotificationsSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: NotificationsScreen(
            items: vm.notifications,
            onBack: () => setState(() => _subScreen = null),
            onMarkRead: vm.markNotificationRead,
          ),
        );

      case _ProfileSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: ProfilePlansScreen(
            profile: effectiveProfile,
            onBack: () => setState(() => _subScreen = null),
            onEditProfile: () => setState(() => _subScreen = const _EditRoleSub()),
            onToggleAvailability: vm.toggleAvailability,
            onSelectCityPreset: vm.updateLocation,
            onSignOut: auth.signOut,
          ),
        );

      case _EditRoleSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = const _ProfileSub());
          },
          child: RoleOnboardingScreen(
            initialName: effectiveProfile.displayName,
            initialProfile: effectiveProfile,
            verificationDocs: vm.verificationDocs,
            onUploadDoc: vm.uploadVerificationDoc,
            onDeleteDoc: vm.deleteVerificationDoc,
            onNotify: vm.emitMessage,
            onSave: ({
              required displayName,
              required phone,
              required city,
              required address,
              required clinicName,
              required role,
              required specialty,
              required licenseNumber,
              required consultationFeeNgn,
              required available,
              required latitude,
              required longitude,
              required bio,
              required bankName,
              required accountNumber,
              required accountName,
              required photoBase64,
            }) async {
              final ok = await vm.saveProfile(
                displayName: displayName,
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
              if (ok && mounted) {
                setState(() => _subScreen = const _ProfileSub());
              }
              return ok;
            },
          ),
        );

      case _SubscriptionsSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => setState(() => _subScreen = null),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Consultation Plans'),
              actions: const [SpecThemeToggleButton()],
            ),
            body: SubscriptionScreen(
              profile: effectiveProfile,
              subscriptions: vm.subscriptions,
              onSubscribe: vm.activateSubscription,
            ),
          ),
        );

      case _WalletSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => setState(() => _subScreen = null),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Wallet & Payouts'),
              actions: const [SpecThemeToggleButton()],
            ),
            body: WalletScreen(
              currentUserId: vm.currentUserId,
              profile: effectiveProfile,
              wallet: vm.wallet,
              payments: vm.payments,
              withdrawals: vm.withdrawals,
              onEnsureWallet: vm.ensureWalletExists,
              onSaveBankDetails: vm.saveBankDetails,
              onRequestWithdrawal: vm.requestWithdrawal,
            ),
          ),
        );

      case _AdminSub():
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _subScreen = null);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => setState(() => _subScreen = null),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: const Text('Admin Console'),
              actions: const [SpecThemeToggleButton()],
            ),
            body: AdminConsoleScreen(
              isAdmin: vm.isAdmin,
              adminEmail: vm.initialEmail,
              directory: vm.directory,
              institutions: vm.institutions,
              activeEmergencies: vm.activeEmergencies,
              allUsers: vm.adminUsers,
              allWithdrawals: vm.adminWithdrawals,
              allDocs: vm.adminDocs,
              allPayments: vm.adminPayments,
              allSubscriptions: vm.adminSubscriptions,
              allComplaints: vm.adminComplaints,
              allEmergencies: vm.adminEmergencies,
              allConsultations: vm.adminConsultations,
              onStartAdminStreams: vm.startAdminStreams,
              onUpdateUserStatus: vm.adminUpdatePractitionerStatus,
              onRemoveUser: vm.adminRemoveUser,
              onVerifyInstitution: vm.verifyInstitution,
              onDeleteInstitution: vm.adminDeleteInstitution,
              onReviewDoc: vm.adminReviewDoc,
              onProcessWithdrawal: vm.adminProcessWithdrawal,
              onRespondComplaint: vm.adminRespondComplaint,
              onUpdateEmergencyStatus: vm.updateEmergencyStatus,
              onNotify: vm.emitMessage,
            ),
          ),
        );
    }
  }

  Widget _buildMainShell(
    SpecViewModel vm,
    SpecAuthService auth,
    UserProfile effectiveProfile,
  ) {
    final screen = switch (_selectedTab) {
      0 => HomeDashboardScreen(
          profile: effectiveProfile,
          currentUserId: vm.currentUserId,
          isAdmin: vm.isAdmin,
          directory: vm.directory,
          institutions: vm.institutions,
          consultations: vm.consultations,
          activeEmergencies: vm.activeEmergencies,
          payments: vm.payments,
          unreadNotifCount: vm.unreadNotifCount,
          onToggleAvailability: vm.toggleAvailability,
          onAutoMatch: () => _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.autoMatchNearestPractitioner();
            if (room != null && mounted) {
              setState(() => _subScreen = _ChatSub(room));
            }
          }),
          onOpenDiscover: () => setState(() => _selectedTab = 1),
          onOpenEmergency: () => setState(() => _selectedTab = 3),
          onOpenRegisterInstitution: () =>
              _openRegisterInstitution(vm, effectiveProfile),
          onOpenPayments: () => setState(() => _subScreen = const _PaymentsSub()),
          onOpenCases: () => setState(() => _subScreen = const _CasesSub()),
          onOpenNotifications: () =>
              setState(() => _subScreen = const _NotificationsSub()),
          onOpenProfile: () => setState(() => _subScreen = const _ProfileSub()),
          onOpenSubscriptions: () =>
              setState(() => _subScreen = const _SubscriptionsSub()),
          onOpenWallet: () => setState(() => _subScreen = const _WalletSub()),
          onOpenAdmin: () => setState(() => _subScreen = const _AdminSub()),
          onStartChatWithPeer: (peer) => _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.openConsultationWithPeer(peer);
            if (room != null && mounted) {
              setState(() => _subScreen = _ChatSub(room));
            }
          }),
          onStartCallWithPeer: (peer, isVideo) =>
              _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.openConsultationWithPeer(peer);
            if (room != null && mounted) {
              vm.startOutgoingCall(
                room,
                isVideo ? CallMode.video : CallMode.audio,
              );
            }
          }),
        ),
      1 => DiscoverScreen(
          profile: effectiveProfile,
          currentUserId: vm.currentUserId,
          directory: vm.directory,
          institutions: vm.institutions,
          onUpdateGps: vm.updateLocation,
          onAutoMatch: (role) => _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.autoMatchNearestPractitioner(roleFilter: role);
            if (room != null && mounted) {
              setState(() => _subScreen = _ChatSub(room));
            }
          }),
          onChatWithPeer: (peer) => _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.openConsultationWithPeer(peer);
            if (room != null && mounted) {
              setState(() => _subScreen = _ChatSub(room));
            }
          }),
          onCallWithPeer: (peer, isVideo) =>
              _ensureSubscribedOrRedirect(vm, () async {
            final room = await vm.openConsultationWithPeer(peer);
            if (room != null && mounted) {
              vm.startOutgoingCall(
                room,
                isVideo ? CallMode.video : CallMode.audio,
              );
            }
          }),
          onPayForPeer: (peer) => _openPaymentSheet(
            vm,
            effectiveProfile,
            providerId: peer.userId,
            providerName: peer.displayName,
            amountNgn: peer.consultationFeeNgn,
            serviceName: peer.specialty.isEmpty
                ? 'Medical Consultation & Care'
                : peer.specialty,
          ),
          onPayForInstitution: (inst) => _openPaymentSheet(
            vm,
            effectiveProfile,
            providerId: inst.ownerId,
            providerName: inst.name,
            institutionId: inst.id,
            amountNgn: inst.consultationFeeNgn > 0 ? inst.consultationFeeNgn : 15000,
            serviceName: '${inst.name} Service',
          ),
          onRegisterInstitution: () =>
              _openRegisterInstitution(vm, effectiveProfile),
          onNotify: vm.emitMessage,
        ),
      2 => ConsultationsScreen(
          currentUserId: vm.currentUserId,
          consultations: vm.consultations,
          onOpenChat: (room) => setState(() => _subScreen = _ChatSub(room)),
          onStartCall: (room, mode) => vm.startOutgoingCall(room, mode),
          onBrowseDirectory: () => setState(() => _selectedTab = 1),
        ),
      3 => EmergencyScreen(
          profile: effectiveProfile,
          currentUserId: vm.currentUserId,
          emergencyProfile: vm.emergencyProfile,
          activeEmergencies: vm.activeEmergencies,
          myEmergencies: vm.myEmergencies,
          onSaveMedicalId: vm.saveEmergencyProfile,
          onBroadcastSos: vm.broadcastEmergency,
          onRespond: vm.respondToEmergency,
          onUpdateStatus: vm.updateEmergencyStatus,
        ),
      _ => HubScreen(
          profile: effectiveProfile,
          isAdmin: vm.isAdmin,
          caseCount: vm.cases.length,
          paymentCount: vm.payments.length,
          unreadNotifCount: vm.unreadNotifCount,
          onOpenCases: () => setState(() => _subScreen = const _CasesSub()),
          onOpenPayments: () => setState(() => _subScreen = const _PaymentsSub()),
          onOpenComplaints: () =>
              setState(() => _subScreen = const _ComplaintsSub()),
          onOpenNotifications: () =>
              setState(() => _subScreen = const _NotificationsSub()),
          onOpenProfile: () => setState(() => _subScreen = const _ProfileSub()),
          onOpenRegisterInstitution: () =>
              _openRegisterInstitution(vm, effectiveProfile),
          onOpenAdmin: () => setState(() => _subScreen = const _AdminSub()),
          onOpenSubscriptions: () =>
              setState(() => _subScreen = const _SubscriptionsSub()),
          onOpenWallet: () => setState(() => _subScreen = const _WalletSub()),
          onSignOut: auth.signOut,
        ),
    };

    const destinations = [
      NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.explore_rounded), label: 'Discover'),
      NavigationDestination(icon: Icon(Icons.forum_rounded), label: 'Consults'),
      NavigationDestination(icon: Icon(Icons.emergency_rounded), label: 'SOS'),
      NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'More'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 600;
        if (useRail) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedTab,
                    onDestinationSelected: (i) =>
                        setState(() => _selectedTab = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                          icon: Icon(Icons.home_rounded), label: Text('Home')),
                      NavigationRailDestination(
                          icon: Icon(Icons.explore_rounded),
                          label: Text('Discover')),
                      NavigationRailDestination(
                          icon: Icon(Icons.forum_rounded),
                          label: Text('Consults')),
                      NavigationRailDestination(
                          icon: Icon(Icons.emergency_rounded),
                          label: Text('SOS')),
                      NavigationRailDestination(
                          icon: Icon(Icons.grid_view_rounded),
                          label: Text('More')),
                    ],
                  ),
                  Expanded(child: screen),
                ],
              ),
            ),
          );
        }
        return Scaffold(
          body: SafeArea(child: screen),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedTab,
            onDestinationSelected: (i) => setState(() => _selectedTab = i),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
