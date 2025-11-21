import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserProfile?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        DocumentSnapshot doc = await _db.collection('user_profiles').doc(user.uid).get();

        if (doc.exists) {
          return UserProfile.fromFirestore(doc.data() as Map<String, dynamic>, user.uid);
        } else {
          await _auth.signOut();
          return null;
        }
      }
      return null;
    } catch (e) {
      print('Error de inicio de sesión: $e');
      return null;
    }
  }

  // Metodo cerrar sesión
  Future<void> signOut() async {
    return _auth.signOut();
  }

  // Obtiene el ID del usuario
  String? getCurrentUserUid() {
    return _auth.currentUser?.uid;
  }
}