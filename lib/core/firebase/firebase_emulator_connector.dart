import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract final class FirebaseEmulatorConnector {
  static Future<void> connect({
    required String host,
    required int authPort,
    required int firestorePort,
  }) async {
    await FirebaseAuth.instance.useAuthEmulator(host, authPort);
    FirebaseFirestore.instance.useFirestoreEmulator(host, firestorePort);
  }
}
