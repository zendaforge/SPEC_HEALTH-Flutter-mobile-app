import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/spec_models.dart';

class SpecAuthService extends ChangeNotifier {
  static const _demoUidKey = 'spec_demo_uid';
  static const _demoNameKey = 'spec_demo_name';
  static const _demoEmailKey = 'spec_demo_email';
  static const _demoRoleKey = 'spec_demo_role';

  final bool firebaseReady;
  SpecAuthUser? _currentUser;
  CareRole _preferredRole = CareRole.patient;
  bool _initialized = false;
  StreamSubscription<User?>? _authSub;

  SpecAuthService({required this.firebaseReady}) {
    _init();
  }

  SpecAuthUser? get currentUser => _currentUser;
  CareRole get preferredRole => _preferredRole;
  bool get initialized => _initialized;

  Future<void> _init() async {
    if (firebaseReady) {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId:
              '427678788657-c3bc9m8ebipm367kvkds98nbac81o2ef.apps.googleusercontent.com',
        );
      } catch (_) {}
      _authSub = FirebaseAuth.instance.authStateChanges().listen((fbUser) {
        if (fbUser != null) {
          _currentUser = SpecAuthUser(
            uid: fbUser.uid,
            displayName: fbUser.displayName ?? '',
            email: fbUser.email ?? '',
            isDemo: false,
          );
          _initialized = true;
          notifyListeners();
        } else {
          _restoreLocalSession();
        }
      });
    } else {
      await _restoreLocalSession();
    }
  }

  Future<void> _restoreLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_demoUidKey);
    if (uid != null && uid.isNotEmpty) {
      _currentUser = SpecAuthUser(
        uid: uid,
        displayName: prefs.getString(_demoNameKey) ?? 'SPEC_HEALTH Member',
        email: prefs.getString(_demoEmailKey) ?? 'member@spechealth.app',
        isDemo: true,
      );
      _preferredRole = CareRole.fromRaw(prefs.getString(_demoRoleKey));
    } else {
      _currentUser = null;
    }
    _initialized = true;
    notifyListeners();
  }

  /// Attempts live Google Sign-In when Firebase is configured.
  /// Returns null on success, or an error message on failure.
  Future<String?> signInWithGoogle({bool forAdminPortal = false}) async {
    if (!firebaseReady || Firebase.apps.isEmpty) {
      return 'Firebase config not bundled yet. Use Quick Access below to test all features right away.';
    }
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final auth = account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        return 'Google Sign-In did not return an ID token.';
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final fbUser = userCred.user;
      if (fbUser == null) {
        return 'Sign-in did not complete.';
      }
      _currentUser = SpecAuthUser(
        uid: fbUser.uid,
        displayName: fbUser.displayName ?? account.displayName ?? 'Member',
        email: fbUser.email ?? account.email,
        isDemo: false,
      );
      if (forAdminPortal) {
        _preferredRole = CareRole.admin;
      }
      notifyListeners();
      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return '';
      }
      return e.description ?? 'Google Sign-In failed.';
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  /// Instant offline/preview session so the APK works seamlessly without external keys.
  Future<void> signInWithLocalProfile({
    required String uid,
    required String displayName,
    required String email,
    required CareRole role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_demoUidKey, uid);
    await prefs.setString(_demoNameKey, displayName);
    await prefs.setString(_demoEmailKey, email);
    await prefs.setString(_demoRoleKey, role.wireName);

    _preferredRole = role;
    _currentUser = SpecAuthUser(
      uid: uid,
      displayName: displayName,
      email: email,
      isDemo: true,
    );
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_demoUidKey);
    await prefs.remove(_demoNameKey);
    await prefs.remove(_demoEmailKey);
    await prefs.remove(_demoRoleKey);
    if (firebaseReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    _currentUser = null;
    _preferredRole = CareRole.patient;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
