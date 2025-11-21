import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  void setOnline() {
    if (_uid == null) return;

    final userStatusDatabaseRef = _database.ref('/status/$_uid');

    final isOnline = {
      'isOnline': true,
      'last_seen': ServerValue.timestamp,
    };

    final isOffline = {
      'isOnline': false,
      'last_seen': ServerValue.timestamp,
    };

    // Use onDisconnect to set the user's status to offline when they disconnect.
    userStatusDatabaseRef.onDisconnect().set(isOffline).then((_) {
      // Set the user's status to online once the onDisconnect is registered.
      userStatusDatabaseRef.set(isOnline);
    });
  }

  void setOffline() {
    if (_uid == null) return;

    final userStatusDatabaseRef = _database.ref('/status/$_uid');
    final isOffline = {
      'isOnline': false,
      'last_seen': ServerValue.timestamp,
    };
    userStatusDatabaseRef.set(isOffline);
  }
}
