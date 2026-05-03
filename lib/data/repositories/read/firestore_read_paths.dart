import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;

class FirestoreReadPaths {
  static String uidForUserId(int userId) => 'u_$userId';
  
  static String runtimeUidForUserId(int userId) {
    final authUid = FirebaseAuth.instance.currentUser?.uid;
    if (authUid != null && authUid.trim().isNotEmpty) {
      return authUid.trim();
    }
    return uidForUserId(userId);
  }

  static String userDoc(int userId) => 'users/${runtimeUidForUserId(userId)}';

  static String friendCards(int userId) => '${userDoc(userId)}/friend_cards';

  static String notifications(int userId) => '${userDoc(userId)}/notifications';

  static String sessionCards(int userId) => '${userDoc(userId)}/session_cards';

  static String sessionDoc(int sessionId) => 'sessions/$sessionId';

  static String sessionParticipants(int sessionId) =>
      '${sessionDoc(sessionId)}/participants';

  static String sessionJournal(int sessionId) =>
      '${sessionDoc(sessionId)}/journal';
}
