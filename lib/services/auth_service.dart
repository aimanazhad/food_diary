
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      FirebaseFirestore.instance;

  // Get current logged-in user
  User? get currentUser => _auth.currentUser;

  // Monitor authentication state
  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // REGISTER
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    try {
      // Save user's display name
      await user.updateDisplayName(name.trim());

      // Create user profile in Firestore
      await _ensureProfile(
        user,
        name: name.trim(),
      );
    } finally {
      // Return user to login flow
      await _auth.signOut();
    }
  }

  // LOGIN
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      // Restore missing profile if necessary
      await _ensureProfile(credential.user!);
      return credential;
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  // CREATE USER PROFILE
  Future<void> _ensureProfile(
    User user, {
    String? name,
  }) async {
    final userRef =
        _firestore.collection('users').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);

      if (!snapshot.exists) {
        transaction.set(userRef, {
          'uid': user.uid,
          'name': name ?? user.displayName ?? '',
          'email': user.email ?? '',
          'dailyBudget': null,
          'createdAt': user.metadata.creationTime != null
              ? Timestamp.fromDate(
                  user.metadata.creationTime!,
                )
              : FieldValue.serverTimestamp(),
        });
      }
    });
  }

  // FORGOT PASSWORD
  Future<void> resetPassword({
    required String email,
  }) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
