import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../controllers/settings_controller.dart';
import '../services/backup_service.dart';
import 'design.dart';
import 'date_presentation.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({
    super.key,
    required this.organization,
    required this.settings,
  });

  final OrganizationController organization;
  final SettingsController settings;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  bool busy = false;

  BackupService get _backup => BackupService(
    organization: widget.organization,
    settings: widget.settings,
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: busy ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: strings.back,
                  ),
                  Expanded(
                    child: Text(
                      strings.backupAndRestore,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (busy) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, color: brandBlue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            strings.backupEncryptionNotice,
                            style: const TextStyle(color: mutedText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionLabel(strings.localData),
                  _ActionCard(
                    title: strings.exportBackup,
                    subtitle: strings.exportBackupDescription,
                    icon: Icons.file_upload_outlined,
                    onTap: busy ? null : _export,
                  ),
                  const SizedBox(height: 9),
                  _ActionCard(
                    title: strings.restoreBackup,
                    subtitle: strings.restoreBackupDescription,
                    icon: Icons.file_download_outlined,
                    onTap: busy ? null : _restore,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.latestBackup,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _backupDate(widget.settings.lastBackupAt, strings),
                          style: const TextStyle(color: mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export() async {
    setState(() => busy = true);
    try {
      final archive = await _backup.createBackup();
      if (!mounted) return;
      final shouldSave = await _showArchiveDetails(
        archive,
        title: AppLocalizations.of(context).exportBackup,
        action: AppLocalizations.of(context).saveBackup,
      );
      if (!mounted || !shouldSave) return;
      final uri = await FilePicker.saveFile(
        fileName: _backupFileName('backup'),
        bytes: archive.bytes,
        mimeType: 'application/json',
        dialogTitle: AppLocalizations.of(context).saveBackup,
      );
      if (uri == null) return;
      await widget.settings.setLastBackupAt(DateTime.now().toUtc());
      if (mounted) _showMessage(AppLocalizations.of(context).backupExported);
    } catch (error) {
      if (mounted) _showMessage(_failureMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => busy = true);
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: AppLocalizations.of(context).chooseBackupFile,
        type: FileType.custom,
        allowedExtensions: const ['sbbackup', 'json'],
      );
      if (file == null) return;
      final input = await file.readAsBytes();
      final BackupArchive archive;
      try {
        archive = BackupService.parseBackup(input);
      } catch (_) {
        if (mounted) {
          _showMessage(AppLocalizations.of(context).invalidBackupFile);
        }
        return;
      }
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      final shouldReplace = await _showArchiveDetails(
        archive,
        title: strings.restoreBackup,
        action: strings.replaceLocalData,
        warning: strings.replaceDataWarning,
      );
      if (!mounted || !shouldReplace) return;

      final safetyCopy = await _backup.createBackup();
      if (safetyCopy.totalRecords > 0) {
        final saved = await FilePicker.saveFile(
          fileName: _backupFileName('safety'),
          bytes: safetyCopy.bytes,
          mimeType: 'application/json',
          dialogTitle: strings.saveSafetyCopy,
        );
        if (saved == null) {
          if (mounted) _showMessage(strings.safetyCopyCanceled);
          return;
        }
      }
      await _backup.restoreBackup(archive, safetyCopy: safetyCopy);
      if (mounted) _showMessage(strings.backupRestored);
    } catch (error) {
      if (mounted) _showMessage(_failureMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> _showArchiveDetails(
    BackupArchive archive, {
    required String title,
    required String action,
    String? warning,
  }) async {
    final strings = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360, maxHeight: 460),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _InfoRow(
                      strings.backupDate,
                      _backupDate(archive.exportedAt, strings),
                    ),
                    _InfoRow(
                      strings.backupFormatVersion,
                      '${archive.formatVersion}',
                    ),
                    _InfoRow(
                      strings.backupFileSize,
                      _formatBytes(archive.bytes.length),
                    ),
                    _InfoRow(
                      strings.backupOriginalFileBytes,
                      _formatBytes(archive.totalBytes),
                    ),
                    const Divider(height: 22),
                    for (final (label, key) in _countLabels(strings))
                      _InfoRow(label, '${archive.counts[key] ?? 0}'),
                    if (warning != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        warning,
                        style: const TextStyle(color: Color(0xFFB63C34)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  List<(String, String)> _countLabels(AppLocalizations strings) => [
    (strings.backupAreas, 'areas'),
    (strings.backupProjects, 'projects'),
    (strings.backupFolders, 'folders'),
    (strings.backupTags, 'tags'),
    (strings.backupTasks, 'tasks'),
    (strings.backupNotes, 'notes'),
    (strings.backupDrafts, 'noteDrafts'),
    (strings.backupFiles, 'files'),
    (strings.backupLinks, 'links'),
    (strings.backupEvents, 'events'),
    (strings.backupOccurrences, 'occurrences'),
    (strings.backupRelationships, 'relationships'),
  ];

  String _backupDate(DateTime? date, AppLocalizations strings) {
    if (date == null) return strings.never;
    final local = date.toLocal();
    final dateText = AppDatePresentation.formatMediumDate(context, local);
    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(local));
    return '$dateText · $timeText';
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String _backupFileName(String kind) {
    final now = DateTime.now().toUtc();
    final stamp =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}';
    return 'secondbrain-$kind-$stamp.sbbackup';
  }

  String _failureMessage(Object _) => AppLocalizations.of(context).backupFailed;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      enabled: onTap != null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, color: brandBlue),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(color: mutedText)),
      ],
    ),
  );
}
