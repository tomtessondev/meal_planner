import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for Firebase Storage instance
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

/// Firebase Storage Service for file operations
class FirebaseStorageService {
  final FirebaseStorage _storage;

  FirebaseStorageService(this._storage);

  // ==================== RECIPE IMAGES ====================

  /// Upload recipe image
  Future<String> uploadRecipeImage({
    required String recipeId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('recipes/$recipeId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors du téléchargement de l\'image: $e';
    }
  }

  /// Delete recipe image
  Future<void> deleteRecipeImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw 'Erreur lors de la suppression de l\'image: $e';
    }
  }

  /// Get recipe image reference
  Reference getRecipeImageRef(String recipeId, String fileName) {
    return _storage.ref().child('recipes/$recipeId/$fileName');
  }

  // ==================== USER PROFILE IMAGES ====================

  /// Upload user profile image
  Future<String> uploadUserProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('users/$userId/profile/avatar.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors du téléchargement de l\'image de profil: $e';
    }
  }

  /// Delete user profile image
  Future<void> deleteUserProfileImage(String userId) async {
    try {
      final ref = _storage.ref().child('users/$userId/profile/avatar.jpg');
      await ref.delete();
    } catch (e) {
      throw 'Erreur lors de la suppression de l\'image de profil: $e';
    }
  }

  /// Get user profile image reference
  Reference getUserProfileImageRef(String userId) {
    return _storage.ref().child('users/$userId/profile/avatar.jpg');
  }

  // ==================== GENERIC FILE OPERATIONS ====================

  /// Upload file with progress tracking
  Future<String> uploadFileWithProgress({
    required String path,
    required File file,
    required Function(double) onProgress,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors du téléchargement du fichier: $e';
    }
  }

  /// Delete file by path
  Future<void> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du fichier: $e';
    }
  }

  /// Delete file by URL
  Future<void> deleteFileByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du fichier: $e';
    }
  }

  /// Get download URL for a file
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw 'Erreur lors de la récupération de l\'URL: $e';
    }
  }

  /// List files in a directory
  Future<ListResult> listFiles(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.listAll();
    } catch (e) {
      throw 'Erreur lors de la liste des fichiers: $e';
    }
  }

  /// Get file metadata
  Future<FullMetadata> getMetadata(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getMetadata();
    } catch (e) {
      throw 'Erreur lors de la récupération des métadonnées: $e';
    }
  }

  /// Update file metadata
  Future<void> updateMetadata({
    required String path,
    required SettableMetadata metadata,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.updateMetadata(metadata);
    } catch (e) {
      throw 'Erreur lors de la mise à jour des métadonnées: $e';
    }
  }

  // ==================== HELPER METHODS ====================

  /// Get file extension from file
  String getFileExtension(File file) {
    return file.path.split('.').last.toLowerCase();
  }

  /// Validate image file
  bool isValidImageFile(File file) {
    final extension = getFileExtension(file);
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  /// Get file size in MB
  double getFileSizeInMB(File file) {
    final bytes = file.lengthSync();
    return bytes / (1024 * 1024);
  }

  /// Validate file size (max 5MB)
  bool isValidFileSize(File file, {double maxSizeMB = 5.0}) {
    return getFileSizeInMB(file) <= maxSizeMB;
  }
}

/// Provider for FirebaseStorageService
final firebaseStorageServiceProvider = Provider<FirebaseStorageService>((ref) {
  return FirebaseStorageService(ref.watch(firebaseStorageProvider));
});
