import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

const localSchemaVersion = 16;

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
      // Version 3 stores per-occurrence completion and display exceptions in
      // their own store; existing recurrence series need no migration.
      // Version 4 adds a deletion tombstone to occurrence exceptions. Older
      // exception rows decode with the tombstone disabled.
      // Version 5 adds optional reminder-offset lists to tasks and events.
      // Existing records decode with an empty list and need no rewrite.
      // Version 6 adds notes and recoverable editor drafts in dedicated stores.
      // Version 7 adds rich note fields and local attachment metadata/blob storage.
      // Existing notes and drafts decode as plain text with no attachments.
      // Version 8 adds an independent local saved-links store; no rewrite is needed.
      // Version 9 adds project folders and optional task folder IDs; old tasks stay at project root.
      // Version 10 adds optional folder IDs to notes, note drafts, files, links,
      // and events. Existing items remain at their project root.
      // Version 11 adds project/global tag records and optional tag ID lists on
      // supported content. Existing items remain untagged.
      // Version 12 adds independent, typed relationships between saved items.
      // Version 13 adds an auxiliary restore journal for crash recovery.
      // Version 14 adds optional destination and date fields to projects.
      // Existing projects decode these Trip fields as null.
      // Version 15 adds the Trip places store; existing workspaces start empty.
      // Version 16 adds dated references to shared Trip content; existing Trips
      // start without itinerary entries.
      if (oldVersion > newVersion) {
        throw StateError('A newer SecondBrain database cannot be opened.');
      }
    },
  );
}
