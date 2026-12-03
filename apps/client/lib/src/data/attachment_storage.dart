import 'package:sembast/sembast.dart';

import 'attachment_storage_contract.dart';
import 'attachment_storage_stub.dart'
    if (dart.library.io) 'attachment_storage_io.dart'
    if (dart.library.js_interop) 'attachment_storage_web.dart'
    as platform;

export 'attachment_storage_contract.dart';

AttachmentStorage createLocalAttachmentStorage(Database database) =>
    platform.createLocalAttachmentStorage(database);
