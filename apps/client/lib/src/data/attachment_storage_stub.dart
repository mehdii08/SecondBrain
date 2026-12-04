import 'dart:typed_data';

import 'package:sembast/sembast.dart';

import 'attachment_storage_contract.dart';

AttachmentStorage createLocalAttachmentStorage(Database database) =>
    const _UnsupportedAttachmentStorage();

class _UnsupportedAttachmentStorage implements AttachmentStorage {
  const _UnsupportedAttachmentStorage();

  @override
  Future<void> delete(String id) async =>
      throw UnsupportedError('Local image storage is unavailable.');

  @override
  Future<Uint8List?> get(String id) async =>
      throw UnsupportedError('Local image storage is unavailable.');

  @override
  Future<void> put(String id, Uint8List bytes) async =>
      throw UnsupportedError('Local image storage is unavailable.');

  @override
  Future<void> replaceAll(Map<String, Uint8List> files) async =>
      throw UnsupportedError('Local image storage is unavailable.');
}
