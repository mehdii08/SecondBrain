import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

const localSchemaVersion = 2;

Future<Database> openLocalDatabase() async {
  final factory = kIsWeb ? databaseFactoryWeb : databaseFactoryIo;
  final path = kIsWeb
      ? 'second_brain.db'
      : '${(await getApplicationDocumentsDirectory()).path}/second_brain.db';
  return factory.openDatabase(
    path,
    version: localSchemaVersion,
    onVersionChanged: (database, oldVersion, newVersion) async {
      // Version 2 adds optional recurrence metadata to tasks and events. Old
      // rows decode with no repeat rule, so no record rewrite is needed.
      if (oldVersion > newVersion) {
        throw StateError('A newer SecondBrain database cannot be opened.');
      }
    },
  );
}
