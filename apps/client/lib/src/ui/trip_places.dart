import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../controllers/organization_controller.dart';
import '../domain/organization.dart';
import 'design.dart';

class TripPlacesSection extends StatefulWidget {
  const TripPlacesSection({
    super.key,
    required this.organization,
    required this.projectId,
    required this.places,
  });

  final OrganizationController organization;
  final String projectId;
  final List<TripPlace> places;

  @override
  State<TripPlacesSection> createState() => _TripPlacesSectionState();
}

class _TripPlacesSectionState extends State<TripPlacesSection> {
  bool expanded = true;

  Future<void> addPlace() => showTripPlaceEditor(
    context,
    widget.organization,
    projectId: widget.projectId,
  );

  Future<void> editPlace(TripPlace place) => showTripPlaceEditor(
    context,
    widget.organization,
    projectId: widget.projectId,
    place: place,
  );

  Future<void> deletePlace(TripPlace place) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.delete),
        content: Text(strings.deleteItemConfirmation(place.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final references = await widget.organization.deleteTripPlace(place);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showReplacingSnackBar(
            SnackBar(
              content: Text(strings.itemDeleted),
              action: SnackBarAction(
                label: strings.undo,
                onPressed: () => widget.organization.restoreTripPlace(
                  place,
                  references: references,
                ),
              ),
            ),
          );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
      }
    }
  }

  Widget? placeSubtitle(TripPlace place) {
    final details = <String>[
      if (place.address?.isNotEmpty == true) place.address!,
      if (place.latitude != null && place.longitude != null)
        '${place.latitude}, ${place.longitude}',
      if (place.notes.isNotEmpty) place.notes,
    ];
    return details.isEmpty
        ? null
        : Text(
            details.join('\n'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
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
                          Icon(Icons.place_outlined, color: brandBlue),
                          const SizedBox(width: 10),
                          Text(
                            strings.places,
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
                              child: Text('${widget.places.length}'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: strings.addPlace,
                  onPressed: addPlace,
                  icon: Icon(Icons.location_on_outlined, color: brandBlue),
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
            if (expanded) ...[
              if (widget.places.isEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
                  child: Column(
                    children: [
                      Text(
                        strings.noPlacesYet,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: appMutedText(context)),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: addPlace,
                        icon: Icon(Icons.location_on_outlined),
                        label: Text(strings.addPlace),
                      ),
                    ],
                  ),
                )
              else
                for (final place in widget.places)
                  ListTile(
                    onTap: () => editPlace(place),
                    leading: Icon(Icons.location_on_outlined, color: brandBlue),
                    title: Text(place.name),
                    subtitle: placeSubtitle(place),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (place.mapUrl?.isNotEmpty == true)
                          IconButton(
                            tooltip: strings.mapUrl,
                            onPressed: () =>
                                launchUrl(Uri.parse(place.mapUrl!)),
                            icon: Icon(Icons.map_outlined),
                          ),
                        PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              editPlace(place);
                            } else {
                              deletePlace(place);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(strings.edit),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(strings.delete),
                            ),
                          ],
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

Future<void> showTripPlaceEditor(
  BuildContext context,
  OrganizationController organization, {
  required String projectId,
  TripPlace? place,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 430),
  backgroundColor: appPageColor(context),
  builder: (_) => _TripPlaceEditorSheet(
    organization: organization,
    projectId: projectId,
    place: place,
  ),
);

class _TripPlaceEditorSheet extends StatefulWidget {
  const _TripPlaceEditorSheet({
    required this.organization,
    required this.projectId,
    this.place,
  });

  final OrganizationController organization;
  final String projectId;
  final TripPlace? place;

  @override
  State<_TripPlaceEditorSheet> createState() => _TripPlaceEditorSheetState();
}

class _TripPlaceEditorSheetState extends State<_TripPlaceEditorSheet> {
  late final TextEditingController name;
  late final TextEditingController address;
  late final TextEditingController mapUrl;
  late final TextEditingController latitude;
  late final TextEditingController longitude;
  late final TextEditingController notes;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    name = TextEditingController(text: place?.name ?? '');
    address = TextEditingController(text: place?.address ?? '');
    mapUrl = TextEditingController(text: place?.mapUrl ?? '');
    latitude = TextEditingController(text: place?.latitude?.toString() ?? '');
    longitude = TextEditingController(text: place?.longitude?.toString() ?? '');
    notes = TextEditingController(text: place?.notes ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    address.dispose();
    mapUrl.dispose();
    latitude.dispose();
    longitude.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final strings = AppLocalizations.of(context);
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showReplacingSnackBar(SnackBar(content: Text(strings.nameRequired)));
      return;
    }
    final mapValue = mapUrl.text.trim();
    if (mapValue.isNotEmpty) {
      final uri = Uri.tryParse(mapValue);
      if (uri == null ||
          !uri.hasAuthority ||
          (uri.scheme != 'https' && uri.scheme != 'http')) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.invalidMapUrl)));
        return;
      }
    }
    final latitudeText = latitude.text.trim();
    final longitudeText = longitude.text.trim();
    final latitudeValue = latitudeText.isEmpty
        ? null
        : double.tryParse(latitudeText);
    final longitudeValue = longitudeText.isEmpty
        ? null
        : double.tryParse(longitudeText);
    final invalidCoordinates =
        (latitudeText.isNotEmpty && latitudeValue == null) ||
        (longitudeText.isNotEmpty && longitudeValue == null) ||
        (latitudeValue == null) != (longitudeValue == null) ||
        (latitudeValue != null &&
            (!latitudeValue.isFinite ||
                latitudeValue < -90 ||
                latitudeValue > 90)) ||
        (longitudeValue != null &&
            (!longitudeValue.isFinite ||
                longitudeValue < -180 ||
                longitudeValue > 180));
    if (invalidCoordinates) {
      ScaffoldMessenger.of(context)
          .showReplacingSnackBar(SnackBar(content: Text(strings.invalidCoordinates)));
      return;
    }
    setState(() => saving = true);
    try {
      await widget.organization.saveTripPlace(
        existing: widget.place,
        projectId: widget.projectId,
        name: name.text,
        address: address.text,
        mapUrl: mapValue,
        latitude: latitudeValue,
        longitude: longitudeValue,
        notes: notes.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showReplacingSnackBar(SnackBar(content: Text(strings.saveFailed)));
        setState(() => saving = false);
      }
    }
  }

  Widget field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int minLines = 1,
    int maxLines = 1,
    TextCapitalization capitalization = TextCapitalization.sentences,
  }) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: appSurfaceColor(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = widget.place == null ? strings.addPlace : strings.edit;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: strings.cancel,
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  tooltip: strings.save,
                  onPressed: saving ? null : save,
                  icon: Icon(Icons.check_circle, color: brandBlue, size: 31),
                ),
              ],
            ),
            const SizedBox(height: 10),
            field(
              strings.placeName,
              name,
              capitalization: TextCapitalization.words,
            ),
            field(strings.address, address),
            field(
              strings.mapUrl,
              mapUrl,
              keyboardType: TextInputType.url,
              capitalization: TextCapitalization.none,
            ),
            Row(
              children: [
                Expanded(
                  child: field(
                    strings.latitude,
                    latitude,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    capitalization: TextCapitalization.none,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: field(
                    strings.longitude,
                    longitude,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    capitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
            field(strings.placeNotes, notes, minLines: 3, maxLines: 5),
          ],
        ),
      ),
    );
  }
}
