import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/services/firebase_service.dart';

/// Handles Firebase Storage upload and delete operations
class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() => _instance;

  StorageService._internal();

  final FirebaseService _firebase = FirebaseService();

  /// Uploads a photo file for an order and returns its download URL
  Future<String> uploadPhoto(
      String orderId, String filePath, String type) async {
    final file = File(filePath);
    final fileName = '${type}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _firebase.storage
        .ref()
        .child(AppConstants.photosStoragePath)
        .child(orderId)
        .child(fileName);

    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Uploads a signature file for an order and returns its download URL
  Future<String> uploadSignature(
      String orderId, String filePath, String type) async {
    final file = File(filePath);
    final fileName = '${type}_${DateTime.now().millisecondsSinceEpoch}.png';
    final ref = _firebase.storage
        .ref()
        .child(AppConstants.signaturesStoragePath)
        .child(orderId)
        .child(fileName);

    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/png'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Uploads raw bytes (e.g. from a signature canvas) and returns the download URL
  Future<String> uploadBytes(
      String orderId, List<int> bytes, String type) async {
    final fileName = '${type}_${DateTime.now().millisecondsSinceEpoch}.png';
    final ref = _firebase.storage
        .ref()
        .child(AppConstants.signaturesStoragePath)
        .child(orderId)
        .child(fileName);

    final uploadTask = await ref.putData(
      Uint8List.fromList(bytes),
      SettableMetadata(contentType: 'image/png'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Deletes a file at a given Storage URL
  Future<void> deleteByUrl(String url) async {
    try {
      final ref = _firebase.storage.refFromURL(url);
      await ref.delete();
    } catch (_) {
      // Ignore errors if the file was already deleted
    }
  }
}
