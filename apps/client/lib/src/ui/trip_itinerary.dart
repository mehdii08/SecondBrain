import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'date_presentation.dart';
import 'design.dart';

class TripItinerarySection extends StatefulWidget {
  const TripItinerarySection({
    super.key,
    required this.organization,
    required this.project,
    required this.entries,
    required this.onOpenTask,
    required this.onOpenEvent,
    required this.onOpenPlace,
    required this.onOpenNote,
  });

  final OrganizationController organization;
  final Project project;
  final List<TripItineraryEntry> entries;
  final ValueChanged<ProjectTask> onOpenTask;
  final ValueChanged<CalendarEvent> onOpenEvent;
  final ValueChanged<TripPlace> onOpenPlace;
  final ValueChanged<Note> onOpenNote;

  @override
  State<TripItinerarySection> createState() => _TripItinerarySectionState();
}

class _TripItinerarySectionState extends State<TripItinerarySection> {
  bool expanded = true;

  List<_ItineraryCandidate> get candidates {
    final projectId = widget.project.id;
    final result = <_ItineraryCandidate>[
      for (final item in widget.organization.tasks)
        if (item.projectId == projectId)
          _ItineraryCandidate(
            type: TripItineraryContentType.task,
            id: item.id,
            title: item.title,
          ),
      for (final item in widget.organization.events)
        if (item.projectId == projectId)
          _ItineraryCandidate(
            type: TripItineraryContentType.event,
            id: item.id,
            title: item.title,
          ),
      for (final item in widget.organization.tripPlaces)
        if (item.projectId == projectId)
          _ItineraryCandidate(
            type: TripItineraryContentType.place,
            id: item.id,
            title: item.name,
          ),
      for (final item in widget.organization.notes)
        if (item.projectId == projectId)
          _ItineraryCandidate(
            type: TripItineraryContentType.note,
            id: item.id,
            title: item.title.isEmpty ? item.preview : item.title,
          ),
    ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return result;
  }

  Future<void> addEntry() async {
    final strings = AppLocalizations.of(context);
    final available = candidates;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context)
          .showReplacingSnackBar(SnackBar(content: Text(strings.noItineraryCandidates)));
      return;
    }
    final project = widget.project;
    final firstDate = project.tripStartDate == null
        ? DateTime(2000)
        : DateTime.parse(project.tripStartDate!);
    final lastDate = project.tripEndDate == null
        ? DateTime(2100, 12, 31)
        : DateTime.parse(project.tripEndDate!);
    var initialDate = DateUtils.dateOnly(DateTime.now());
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;
    final date = await showAppDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: strings.itineraryDate,
    );
    if (date == null || !mounted) return;
    final travelDate = _dateKey(date);
    final candidate = await showModalBottomSheet<_ItineraryCandidate>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      backgroundColor: appPageColor(context),
      builder: (sheetContext) => _ItineraryCandidateSheet(
        date: date,
        project: project,
        candidates: available,
        alreadyAdded: widget.entries
            .where((entry) => entry.travelDate == travelDate)
            .map((entry) => '${entry.contentType.name}:${entry.contentId}')
            .toSet(),
      ),
    );
    if (candidate == null || !mounted) return;
    try {
      await widget.organization.addTripItineraryEntry(
        projectId: project.id,
        travelDate: travelDate,
        contentType: candidate.type,
        contentId: candidate.id,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showReplacingSnackBar(SnackBar(content: Text(strings.itineraryAlreadyAdded)));
      }
    }
  }

  Future<void> removeEntry(
    TripItineraryEntry entry,
    _ItineraryCandidate? candidate,
  ) async {
    if (candidate == null) return;
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.removeFromItinerary),
        content: Text(strings.removeItineraryItemConfirmation(candidate.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.removeFromItinerary),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.organization.removeTripItineraryEntry(entry);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
      }
    }
  }

  _ItineraryCandidate? candidateFor(TripItineraryEntry entry) {
    final matches = candidates.where(
      (candidate) =>
          candidate.type == entry.contentType &&
          candidate.id == entry.contentId,
    );
    return matches.firstOrNull;
  }

  void openEntry(TripItineraryEntry entry) {
    switch (entry.contentType) {
      case TripItineraryContentType.task:
        final item = widget.organization.tasks
            .where((item) => item.id == entry.contentId)
            .firstOrNull;
        if (item != null) widget.onOpenTask(item);
        break;
      case TripItineraryContentType.event:
        final item = widget.organization.events
            .where((item) => item.id == entry.contentId)
            .firstOrNull;
        if (item != null) widget.onOpenEvent(item);
        break;
      case TripItineraryContentType.place:
        final item = widget.organization.tripPlaces
            .where((item) => item.id == entry.contentId)
            .firstOrNull;
        if (item != null) widget.onOpenPlace(item);
        break;
      case TripItineraryContentType.note:
        final item = widget.organization.notes
            .where((item) => item.id == entry.contentId)
            .firstOrNull;
        if (item != null) widget.onOpenNote(item);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final orderedEntries = widget.entries.toList()
      ..sort((a, b) {
        final dateCompare = a.travelDate.compareTo(b.travelDate);
        return dateCompare != 0 ? dateCompare : a.order.compareTo(b.order);
      });
    final grouped = <String, List<TripItineraryEntry>>{};
    for (final entry in orderedEntries) {
      grouped.putIfAbsent(entry.travelDate, () => []).add(entry);
    }
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 0, 2, 12),
      child: Material(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => expanded = !expanded),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        8,
                        0,
                        8,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.route_outlined, color: brandBlue),
                          const SizedBox(width: 10),
                          Text(
                            strings.itinerary,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: appPageColor(context),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                9,
                                2,
                                9,
                                2,
                              ),
                              child: Text('${widget.entries.length}'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: strings.addToItinerary,
                  onPressed: addEntry,
                  icon: Icon(Icons.event_note_outlined, color: brandBlue),
                ),
                IconButton(
                  tooltip: expanded
                      ? strings.collapseSection
                      : strings.expandSection,
                  onPressed: () => setState(() => expanded = !expanded),
                  icon: Icon(
                    expanded ? Icons.keyboard_arrow_up : Icons.expand_more,
                  ),
                ),
              ],
            ),
            if (expanded && orderedEntries.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
                child: Column(
                  children: [
                    Text(
                      strings.noItineraryItems,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: appMutedText(context)),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: addEntry,
                      icon: const Icon(Icons.event_note_outlined),
                      label: Text(strings.addToItinerary),
                    ),
                  ],
                ),
              )
            else if (expanded)
              for (final group in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 2),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppDatePresentation.formatFullDate(
                        context,
                        DateTime.parse(group.key),
                      ),
                      style: TextStyle(
                        color: appMutedText(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                for (final entry in group.value)
                  if (candidateFor(entry) case final candidate?)
                    ListTile(
                      dense: true,
                      leading: Icon(candidate.icon, color: brandBlue),
                      title: Text(
                        candidate.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(candidate.typeLabel(strings)),
                      onTap: () => openEntry(entry),
                      trailing: PopupMenuButton<String>(
                        tooltip: strings.moreActions,
                        onSelected: (value) {
                          if (value == 'remove') removeEntry(entry, candidate);
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'remove',
                            child: Text(strings.removeFromItinerary),
                          ),
                        ],
                      ),
                    ),
              ],
          ],
        ),
      ),
    );
  }
}

class _ItineraryCandidateSheet extends StatelessWidget {
  const _ItineraryCandidateSheet({
    required this.date,
    required this.project,
    required this.candidates,
    required this.alreadyAdded,
  });

  final DateTime date;
  final Project project;
  final List<_ItineraryCandidate> candidates;
  final Set<String> alreadyAdded;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: appMutedText(context).withValues(alpha: .35),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: strings.cancel,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                  Expanded(
                    child: Text(
                      strings.chooseItineraryItem,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 18, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${strings.itineraryDate}: ${AppDatePresentation.formatFullDate(context, date)} · ${project.name}',
                  style: TextStyle(color: appMutedText(context)),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: candidates.length,
                itemBuilder: (context, index) {
                  final candidate = candidates[index];
                  final key = '${candidate.type.name}:${candidate.id}';
                  final disabled = alreadyAdded.contains(key);
                  return ListTile(
                    enabled: !disabled,
                    leading: Icon(
                      candidate.icon,
                      color: disabled ? appMutedText(context) : brandBlue,
                    ),
                    title: Text(candidate.title),
                    subtitle: Text(candidate.typeLabel(strings)),
                    trailing: disabled
                        ? const Icon(Icons.check, color: brandBlue)
                        : null,
                    onTap: disabled
                        ? null
                        : () => Navigator.pop(context, candidate),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ItineraryCandidate {
  const _ItineraryCandidate({
    required this.type,
    required this.id,
    required this.title,
  });

  final TripItineraryContentType type;
  final String id;
  final String title;

  IconData get icon => switch (type) {
    TripItineraryContentType.task => Icons.check_circle_outline,
    TripItineraryContentType.event => Icons.event_outlined,
    TripItineraryContentType.place => Icons.place_outlined,
    TripItineraryContentType.note => Icons.sticky_note_2_outlined,
  };

  String typeLabel(AppLocalizations strings) => switch (type) {
    TripItineraryContentType.task => strings.tasks,
    TripItineraryContentType.event => strings.events,
    TripItineraryContentType.place => strings.places,
    TripItineraryContentType.note => strings.notes,
  };
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
