import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/constants/app_strings.dart';
import '../data/api/api_service.dart';

class FirebaseChatAuthService {
  FirebaseChatAuthService._();
  static final FirebaseChatAuthService instance = FirebaseChatAuthService._();

  Future<void>? _startFuture;
  final Map<int, String> _expectedUidCache = <int, String>{};

  Future<void> startIfNeeded({int? expectedUserId}) async {
    final expectedFirebaseUid =
        await _resolveExpectedFirebaseUid(expectedUserId);
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final matchesExpectedUser =
          await _matchesExpectedIdentity(
        currentUser,
        expectedUserId: expectedUserId,
        expectedFirebaseUid: expectedFirebaseUid,
      );
      if (matchesExpectedUser) {
        return;
      }
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    if (_startFuture != null) {
      await _startFuture!;
      return;
    }

    _startFuture = _startInternal();
    try {
      await _startFuture!;
    } catch (_) {
      rethrow;
    } finally {
      _startFuture = null;
    }
    final signedInUser = FirebaseAuth.instance.currentUser;
    if (signedInUser == null) {
      throw Exception('Firebase auth user is missing after sign-in');
    }
    final ok = await _matchesExpectedIdentity(
      signedInUser,
      expectedUserId: expectedUserId,
      expectedFirebaseUid: expectedFirebaseUid,
    );
    if (!ok) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      throw Exception('Firebase auth identity mismatch after sign-in');
    }
  }

  Future<void> _startInternal() async {
    try {
      await Firebase.initializeApp();
    } catch (_) {}

    if (FirebaseAuth.instance.currentUser != null) return;

    await _signInWithRetry();
  }

  Future<void> _signInWithRetry() async {
    try {
      await _signInOnce();
    } on FirebaseAuthException catch (error) {
      if (_isFirebaseAuthConfigMissing(error)) {
        throw Exception(
          AppStrings.firebaseAuthNotEnabled,
        );
      }
      if (!_isRetriableAuthError(error)) rethrow;
      await _recoverAndRetry();
    } catch (error) {
      if (_isFirebaseAuthConfigMissing(error)) {
        throw Exception(
          AppStrings.firebaseAuthNotEnabled,
        );
      }
      if (!_isRetriableRawError(error)) rethrow;
      await _recoverAndRetry();
    }
  }

  Future<void> _recoverAndRetry() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await _signInOnce();
  }

  Future<void> _signInOnce() async {
    final token = await ApiService.getFirebaseCustomToken();
    await FirebaseAuth.instance.signInWithCustomToken(token);
  }
  
  Future<bool> _matchesExpectedIdentity(
    User user, {
    required int? expectedUserId,
    required String? expectedFirebaseUid,
  }) async {
    if (expectedFirebaseUid != null &&
        expectedFirebaseUid.isNotEmpty &&
        user.uid != expectedFirebaseUid) {
      return false;
    }
    if (expectedUserId == null) return true;
    try {
      final tokenResult = await user.getIdTokenResult(true);
      final claim = tokenResult.claims?['userId'];
      if (claim is num) return claim.toInt() == expectedUserId;
      if (claim is String) return int.tryParse(claim) == expectedUserId;
    } catch (_) {}
    return false;
  }

  Future<String?> _resolveExpectedFirebaseUid(int? expectedUserId) async {
    if (expectedUserId == null || expectedUserId <= 0) return null;
    final cached = _expectedUidCache[expectedUserId];
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final me = await ApiService.getUser();
      final idRaw = me['id'];
      final id = idRaw is num ? idRaw.toInt() : int.tryParse('$idRaw');
      if (id != expectedUserId) return null;
      final uid = (me['firebase_uid'] ?? '').toString().trim();
      if (uid.isEmpty) return null;
      _expectedUidCache[expectedUserId] = uid;
      return uid;
    } catch (_) {
      return null;
    }
  }

  bool _isRetriableAuthError(FirebaseAuthException error) {
    final code = error.code.toLowerCase();
    final message = (error.message ?? '').toLowerCase();
    return code.contains('internal') ||
        message.contains('internal error');
  }

  bool _isRetriableRawError(Object error) {
    final raw = error.toString().toLowerCase();
    return raw.contains('internal-error') ||
        raw.contains('internal error');
  }

  bool _isFirebaseAuthConfigMissing(Object error) {
    final raw = error.toString().toLowerCase();
    return raw.contains('configuration_not_found');
  }

  Future<void> stop() async {
    _startFuture = null;
    _expectedUidCache.clear();
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }
}

