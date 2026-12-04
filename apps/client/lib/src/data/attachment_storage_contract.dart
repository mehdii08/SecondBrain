import 'dart:typed_data';

abstract interface class AttachmentStorage {
  Future<void> put(String id, Uint8List bytes);

  Future<Uint8List?> get(String id);

  Future<void> delete(String id);

  Future<void> replaceAll(Map<String, Uint8List> files);
}
