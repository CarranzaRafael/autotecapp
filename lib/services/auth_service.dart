import 'package:firebase_auth/firebase_auth.dart';
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/firebase_service.dart';

/// Handles all Firebase Authentication operations
class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() => _instance;

  AuthService._internal();

  final FirebaseService _firebase = FirebaseService();

  /// Signs in with email and password
  /// Returns the [UserModel] on success, throws on failure
  Future<UserModel?> login(String email, String password) async {
    try {
      final credential = await _firebase.auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user == null) return null;
      return await getCurrentUser();
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e.code));
    }
  }

  /// Signs out the currently authenticated user
  Future<void> logout() async {
    await _firebase.auth.signOut();
  }

  /// Returns the currently authenticated [UserModel], or null if not logged in
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebase.auth.currentUser;
    if (firebaseUser == null) return null;

    try {
      final doc = await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(firebaseUser.uid)
          .get();

      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.id, doc.data()!);
    } catch (_) {
      return null;
    }
  }

  /// Stream of Firebase auth state changes
  Stream<User?> get authStateChanges => _firebase.auth.authStateChanges();

  String _authErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Usuario no encontrado';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'invalid-credential':
        return 'Credenciales inválidas';
      case 'invalid-email':
        return 'Email inválido';
      case 'user-disabled':
        return 'Usuario desactivado';
      case 'too-many-requests':
        return 'Demasiados intentos. Intente más tarde';
      default:
        return 'Error de autenticación. Verifique sus credenciales';
    }
  }
}
