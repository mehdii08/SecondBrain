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

  @override
  Future<void> replaceAll(Map<String, Uint8List> files) async {
    final directory = await _attachmentsDirectory;
    final suffix = DateTime.now().microsecondsSinceEpoch;
    final staging = Directory('${directory.path}.staging-$suffix');
    final previous = Directory('${directory.path}.previous-$suffix');
    await staging.create(recursive: true);
    try {
      for (final entry in files.entries) {
        if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(entry.key)) {
          throw ArgumentError.value(entry.key, 'id', 'Invalid attachment ID.');
        }
        await File('${staging.path}${Platform.pathSeparator}${entry.key}.bin')
            .writeAsBytes(entry.value, flush: true);
      }
      if (await directory.exists()) await directory.rename(previous.path);
      try {
        await staging.rename(directory.path);
      } catch (_) {
        if (await directory.exists()) await directory.delete(recursive: true);
        if (await previous.exists()) await previous.rename(directory.path);
        rethrow;
      }
      if (await previous.exists()) await previous.delete(recursive: true);
    } catch (_) {
      if (await staging.exists()) await staging.delete(recursive: true);
      if (!await directory.exists() && await previous.exists()) {
        await previous.rename(directory.path);
      }
      rethrow;
    }
  }
}
