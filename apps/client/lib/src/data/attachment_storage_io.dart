import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';

import 'attachment_storage_contract.dart';

AttachmentStorage createLocalAttachmentStorage(Database database) =>
    _IoAttachmentStorage();

class _IoAttachmentStorage implements AttachmentStorage {
  Future<Directory>? _directory;

  Future<Directory> get _attachmentsDirectory =>
      _directory ??= _openDirectory();

  Future<Directory> _openDirectory() async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}attachments',
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> _fileFor(String id) async {
    if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Invalid attachment ID.');
    }
    final directory = await _attachmentsDirectory;
    return File('${directory.path}${Platform.pathSeparator}$id.bin');
  }

  @override
  Future<void> put(String id, Uint8List bytes) async {
    await (await _fileFor(id)).writeAsBytes(bytes, flush: true);
  }

  @override
  Future<Uint8List?> get(String id) async {
    final file = await _fileFor(id);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> delete(String id) async {
    final file = await _fileFor(id);
    if (await file.exists()) await file.delete();
  }
}
