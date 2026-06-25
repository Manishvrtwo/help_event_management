import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadEventPoster(File file, String eventId) async {
    final ref = _storage.ref().child('event_posters/$eventId.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  Future<void> deleteEventPoster(String eventId) async {
    try {
      await _storage.ref().child('event_posters/$eventId.jpg').delete();
    } catch (_) {}
  }
}
