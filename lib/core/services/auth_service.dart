import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final doc = await _firestore.collection('users').doc(cred.user!.uid).get();
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel> createOrganizerAccount({
    required String email,
    required String name,
    required String phone,
    required String organizationName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: 'HelpEvents@2025',
    );
    final user = UserModel(
      uid: cred.user!.uid,
      name: name,
      email: email.trim(),
      phone: phone,
      role: 'organizer',
      organizationName: organizationName,
      isFirstLogin: true,
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(cred.user!.uid).set(user.toMap());
    return user;
  }

  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser!.updatePassword(newPassword);
    await _firestore
        .collection('users')
        .doc(_auth.currentUser!.uid)
        .update({'isFirstLogin': false});
  }

  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> signOut() => _auth.signOut();
}
