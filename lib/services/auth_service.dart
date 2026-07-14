import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUser?> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email, password: password,
    );
    return getUserData(cred.user!.uid);
  }

  Future<AppUser?> registerWithEmail(String email, String password, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email, password: password,
    );
    await cred.user!.updateDisplayName(name);
    final user = AppUser(
      uid: cred.user!.uid,
      email: email,
      displayName: name,
    );
    await _firestore.collection('users').doc(cred.user!.uid).set(user.toMap());
    return user;
  }

  Future<AppUser?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;
    final auth = await googleUser.authentication;
    final cred = GoogleAuthProvider.credential(
      idToken: auth.idToken, accessToken: auth.accessToken,
    );
    final result = await _auth.signInWithCredential(cred);
    final userDoc = _firestore.collection('users').doc(result.user!.uid);
    final doc = await userDoc.get();
    if (!doc.exists) {
      final user = AppUser(
        uid: result.user!.uid,
        email: result.user!.email,
        displayName: result.user!.displayName ?? 'User',
        photoUrl: result.user!.photoURL,
      );
      await userDoc.set(user.toMap());
      return user;
    }
    return getUserData(result.user!.uid);
  }

  Future<AppUser?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> updateProfile(String? displayName, String? photoUrl) async {
    final user = _auth.currentUser;
    if (user == null) return;
    if (displayName != null) await user.updateDisplayName(displayName);
    if (photoUrl != null) await user.updatePhotoURL(photoUrl);
    final data = <String, dynamic>{};
    if (displayName != null) data['displayName'] = displayName;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (data.isNotEmpty) {
      await _firestore.collection('users').doc(user.uid).update(data);
    }
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }
}
