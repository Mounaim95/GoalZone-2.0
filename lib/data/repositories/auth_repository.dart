import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../datasources/firestore_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirestoreService _firestore = FirestoreService();

  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth {
    if (!isAvailable) {
      throw StateError('Firebase is not configured. Run flutterfire configure first.');
    }
    return FirebaseAuth.instance;
  }

  Stream<User?> get authStateChanges =>
      isAvailable ? _auth.authStateChanges() : const Stream<User?>.empty();

  User? get currentUser => isAvailable ? _auth.currentUser : null;

  Future<UserModel?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (credential.user != null) {
      await _firestore.updateLastLogin(credential.user!.uid);
      return await _firestore.getUser(credential.user!.uid);
    }
    return null;
  }

  Future<UserModel?> signUp(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (credential.user != null) {
      await credential.user!.updateDisplayName(name);

      final user = UserModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      await _firestore.createUser(user);
      return user;
    }
    return null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserModel?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return await _firestore.getUser(user.uid);
  }
}
