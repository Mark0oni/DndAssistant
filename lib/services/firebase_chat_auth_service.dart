import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../data/api/api_service.dart';

class FirebaseChatAuthService {
  FirebaseChatAuthService._();
  static final FirebaseChatAuthService instance = FirebaseChatAuthService._();

  bool _started = false;

  Future<void> startIfNeeded() async {
    if (_started) return;
    _started = true;

    try {
      await Firebase.initializeApp();
    } catch (_) {
      _started = false;
      rethrow;
    }

    // Уже вошли — ничего не делаем.
    if (FirebaseAuth.instance.currentUser != null) return;

    // Кастомный токен с бэкенда (нужен JWT приложения).
    final token = await ApiService.getFirebaseCustomToken();
    await FirebaseAuth.instance.signInWithCustomToken(token);
  }

  Future<void> stop() async {
    _started = false;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }
}

