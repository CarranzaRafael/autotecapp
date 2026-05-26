import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Singleton providing centralized access to all Firebase services
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() => _instance;

  FirebaseService._internal();

  /// Firestore database instance
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Firebase Authentication instance
  FirebaseAuth get auth => FirebaseAuth.instance;

  /// Firebase Storage instance
  FirebaseStorage get storage => FirebaseStorage.instance;
}
