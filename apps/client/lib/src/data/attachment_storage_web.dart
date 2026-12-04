import 'dart:typed_data';

import 'package:sembast/blob.dart';
import 'package:sembast/sembast.dart';

import 'attachment_storage_contract.dart';

AttachmentStorage createLocalAttachmentStorage(Database database) =>
    _WebAttachmentStorage(database);

class _WebAttachmentStorage implements AttachmentStorage {
  _WebAttachmentStorage(this.database);

  final Database database;
  final _blobs = stringMapStoreFactory.store('attachment_blobs');

  @override
  Future<void> put(String id, Uint8List bytes) async {
    await _blobs.record(id).put(database, {'bytes': Blob(bytes)});
  }

  @override
  Future<Uint8List?> get(String id) async {
    final record = await _blobs.record(id).get(database);
    return (record?['bytes'] as Blob?)?.bytes;
  }

  @override
  Future<void> delete(String id) async {
    await _blobs.record(id).delete(database);
  }

  @override
  Future<void> replaceAll(Map<String, Uint8List> files) async {
    await database.transaction((txn) async {
      await _blobs.delete(txn);
      for (final entry in files.entries) {
        await _blobs.record(entry.key).put(txn, {'bytes': Blob(entry.value)});
      }
    });
  }
}
