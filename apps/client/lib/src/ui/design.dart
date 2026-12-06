import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

const pageColor = Color(0xFFF5F4FA);
const brandBlue = Color(0xFF1688F5);
const mutedText = Color(0xFF777780);

extension ReplacingSnackBars on ScaffoldMessengerState {
  void showReplacingSnackBar(SnackBar snackBar) {
    clearSnackBars();
    removeCurrentSnackBar();
    // Flutter persists SnackBars with actions by default. Keep Undo/Open
    // actions available briefly, but make every app message transient.
    showSnackBar(
      SnackBar(
        key: snackBar.key,
        content: snackBar.content,
        backgroundColor: snackBar.backgroundColor,
        elevation: snackBar.elevation,
        margin: snackBar.margin,
        padding: snackBar.padding,
        width: snackBar.width,
        shape: snackBar.shape,
        hitTestBehavior: snackBar.hitTestBehavior,
        behavior: snackBar.behavior,
        action: snackBar.action,
        actionOverflowThreshold: snackBar.actionOverflowThreshold,
        showCloseIcon: snackBar.showCloseIcon,
        closeIconColor: snackBar.closeIconColor,
        duration: const Duration(seconds: 4),
        persist: false,
        animation: snackBar.animation,
        onVisible: snackBar.onVisible,
        dismissDirection: snackBar.dismissDirection,
        clipBehavior: snackBar.clipBehavior,
      ),
    );
  }
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.page,
    required this.surface,
    required this.subtleSurface,
    required this.mutedText,
    required this.outline,
  });

  final Color page;
  final Color surface;
  final Color subtleSurface;
  final Color mutedText;
  final Color outline;

  @override
  AppPalette copyWith({
    Color? page,
    Color? surface,
    Color? subtleSurface,
    Color? mutedText,
    Color? outline,
  }) => AppPalette(
    page: page ?? this.page,
    surface: surface ?? this.surface,
    subtleSurface: subtleSurface ?? this.subtleSurface,
    mutedText: mutedText ?? this.mutedText,
    outline: outline ?? this.outline,
  );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      page: Color.lerp(page, other.page, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
    );
  }
}

const lightAppPalette = AppPalette(
  page: pageColor,
  surface: Colors.white,
  subtleSurface: Color(0xFFF0EFF5),
  mutedText: Color(0xFF62626B),
  outline: Color(0xFFD8D7DE),
);

const darkAppPalette = AppPalette(
  page: Color(0xFF111116),
  surface: Color(0xFF202127),
  subtleSurface: Color(0xFF2B2C33),
  mutedText: Color(0xFFC0C0C9),
  outline: Color(0xFF494A54),
);

AppPalette appPalette(BuildContext context) =>
    Theme.of(context).extension<AppPalette>() ?? lightAppPalette;
Color appPageColor(BuildContext context) => appPalette(context).page;
Color appSurfaceColor(BuildContext context) => appPalette(context).surface;
Color appSubtleSurfaceColor(BuildContext context) =>
    appPalette(context).subtleSurface;
Color appMutedText(BuildContext context) => appPalette(context).mutedText;
Color appOutlineColor(BuildContext context) => appPalette(context).outline;

ThemeData _appTheme(AppPalette palette, Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: brandBlue,
    brightness: brightness,
    surface: palette.surface,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.page,
    canvasColor: palette.surface,
    cardColor: palette.surface,
    dividerColor: palette.outline.withValues(alpha: .65),
    extensions: [palette],
  );
}

final lightAppTheme = _appTheme(lightAppPalette, Brightness.light);
final darkAppTheme = _appTheme(darkAppPalette, Brightness.dark);

enum ContentKind {
  task(0xFFB8D0FA, 0xFF3775CC, Icons.check_box_outlined),
  note(0xFFF4DDAE, 0xFFA37832, Icons.sticky_note_2_outlined),
  file(0xFFB3DDCC, 0xFF398A69, Icons.attach_file),
  link(0xFFD0C2ED, 0xFF7556A9, Icons.link),
  event(0xFFF3C8D1, 0xFFAD526A, Icons.calendar_month_outlined);

  const ContentKind(this._tint, this._ink, this.icon);

  final int _tint;
  final int _ink;
  final IconData icon;

  Color accent(BuildContext context) =>
      Color.lerp(Color(_ink), Theme.of(context).colorScheme.onSurface, .4)!;

  Color backdrop(BuildContext context, {bool strong = false}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = Color(dark ? _ink : _tint);
    final opacity = dark ? (strong ? .48 : .24) : (strong ? 1.0 : .46);
    return Color.alphaBlend(
      tint.withValues(alpha: opacity),
      appSurfaceColor(context),
    );
  }

  BoxDecoration groupDecoration(BuildContext context) => BoxDecoration(
    color: backdrop(context),
    borderRadius: BorderRadius.circular(26),
    border: Border.all(color: accent(context).withValues(alpha: .24)),
  );
}

class ContentGroup extends StatelessWidget {
  const ContentGroup({super.key, required this.kind, required this.child});

  final ContentKind kind;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: kind.groupDecoration(context),
    padding: const EdgeInsets.all(7),
    child: child,
  );
}

class ContentGroupHeading extends StatelessWidget {
  const ContentGroupHeading({
    super.key,
    required this.kind,
    required this.title,
    required this.count,
    this.addLabel,
    this.onAdd,
    this.icon,
    this.expanded,
    this.onToggle,
  });

  final ContentKind kind;
  final String title;
  final int count;
  final String? addLabel;
  final VoidCallback? onAdd;
  final IconData? icon;
  final bool? expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final accent = kind.accent(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: Row(
        children: [
          Icon(icon ?? kind.icon, size: 20, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Text('$count', style: TextStyle(color: accent)),
          if (onAdd != null)
            IconButton(
              tooltip: addLabel,
              onPressed: onAdd,
              icon: Icon(Icons.add, color: accent),
            )
          else
            const SizedBox(width: 8),
          if (onToggle != null)
            IconButton(
              onPressed: onToggle,
              tooltip: title,
              icon: Icon(
                expanded == true ? Icons.expand_less : Icons.expand_more,
                color: accent,
              ),
            ),
        ],
      ),
    );
  }
}

/// Rounded white action with the broken outline used by empty groups.
class DashedAction extends StatelessWidget {
  const DashedAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
    this.accent,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedOutlinePainter(
      color: accent?.withValues(alpha: .45) ?? appOutlineColor(context),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 42,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accent ?? brandBlue, size: 23),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: accent ?? appMutedText(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ContentEmptyState extends StatelessWidget {
  const ContentEmptyState({
    super.key,
    required this.kind,
    required this.message,
    required this.actionLabel,
    required this.onAdd,
    this.title,
    this.headingIcon,
    this.expanded,
    this.onToggle,
  });

  const ContentEmptyState.message({
    super.key,
    required this.kind,
    required this.message,
  }) : actionLabel = null,
       onAdd = null,
       title = null,
       headingIcon = null,
       expanded = null,
       onToggle = null;

  final ContentKind kind;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAdd;
  final String? title;
  final IconData? headingIcon;
  final bool? expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) => ContentGroup(
    kind: kind,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final heading?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ContentGroupHeading(
              kind: kind,
              title: heading,
              count: 0,
              icon: headingIcon,
              expanded: expanded,
              onToggle: onToggle,
            ),
          ),
        if (expanded != false) ...[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: kind.accent(context)),
            ),
          ),
        ],
        if (expanded != false)
          if ((actionLabel, onAdd) case (final label?, final action?))
            Material(
              color: appSurfaceColor(context),
              borderRadius: BorderRadius.circular(20),
              child: DashedAction(
                label: label,
                icon: kind.icon,
                accent: kind.accent(context),
                onPressed: action,
              ),
            ),
      ],
    ),
  );
}

class DashedIcon extends StatelessWidget {
  const DashedIcon({super.key, required this.kind});

  final ContentKind kind;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedOutlinePainter(
      radius: 24,
      color: kind.accent(context).withValues(alpha: .45),
    ),
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: kind.backdrop(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(kind.icon, size: 37, color: kind.accent(context)),
    ),
  );
}

class _DashedOutlinePainter extends CustomPainter {
  _DashedOutlinePainter({
    this.radius = 20,
    this.color = const Color(0xFFD4D4D8),
  });

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 7) {
        canvas.drawPath(metric.extractPath(offset, offset + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOutlinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

const appearanceColors = <Color>[
  Color(0xFFF0443E),
  Color(0xFFFF7917),
  Color(0xFFFFD218),
  Color(0xFF22BF69),
  Color(0xFF12B7A7),
  brandBlue,
  Color(0xFFA84BE8),
];

Color shadedColor(int colorValue, int shade) {
  final amount = <double>[-0.55, -0.3, -0.12, 0, 0.24, 0.48][shade.clamp(0, 5)];
  return Color.lerp(
    Color(colorValue),
    amount < 0 ? Colors.black : Colors.white,
    amount.abs(),
  )!;
}

Color softColor(int colorValue) =>
    Color.lerp(Color(colorValue), Colors.white, 0.86)!;

IconData iconFor(String key) => switch (key) {
  'person' => Icons.person_outline,
  'work' => Icons.laptop_outlined,
  'folder' => Icons.folder_outlined,
  'star' => Icons.star_outline,
  'bookmark' => Icons.bookmark_border,
  'trip' => Icons.flight_outlined,
  'journal' => Icons.auto_stories_outlined,
  'health' => Icons.favorite_border,
  'home' => Icons.home_outlined,
  _ => Icons.crop_portrait_outlined,
};

const iconChoices = <String>[
  'project',
  'folder',
  'work',
  'star',
  'bookmark',
  'person',
  'trip',
  'journal',
  'health',
  'home',
];

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.shade = 3,
    this.size = 46,
  });

  final String iconKey;
  final int colorValue;
  final int shade;
  final double size;

  @override
  Widget build(BuildContext context) {
    final actualColor = shadedColor(colorValue, shade);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: softColor(actualColor.toARGB32()),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(iconFor(iconKey), color: actualColor, size: size * 0.48),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 8),
    child: Text(
      label.toUpperCase(),
      style: TextStyle(
        color: appMutedText(context),
        fontSize: 12,
        letterSpacing: 1.2,
      ),
    ),
  );
}

class SheetHeading extends StatelessWidget {
  const SheetHeading({
    super.key,
    required this.title,
    required this.onClose,
    this.onSave,
    this.onDelete,
    this.saveIcon,
    this.saveTooltip,
  });
  final String title;
  final VoidCallback onClose;
  final VoidCallback? onSave;
  final VoidCallback? onDelete;
  final IconData? saveIcon;
  final String? saveTooltip;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 8),
      Container(
        width: 52,
        height: 5,
        decoration: BoxDecoration(
          color: const Color(0xFFD4D4D9),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 62,
        child: Row(
          children: [
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onDelete == null && onSave == null)
              const SizedBox(width: 48)
            else ...[
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: AppLocalizations.of(context).delete,
                ),
              if (onSave != null)
                IconButton.filled(
                  onPressed: onSave,
                  icon: Icon(saveIcon ?? Icons.check),
                  tooltip: saveTooltip ?? AppLocalizations.of(context).save,
                  style: IconButton.styleFrom(backgroundColor: brandBlue),
                ),
            ],
          ],
        ),
      ),
    ],
  );
}

class ColorAndIconPicker extends StatelessWidget {
  const ColorAndIconPicker({
    super.key,
    required this.iconKey,
    required this.colorValue,
    required this.shade,
    required this.onIconChanged,
    required this.onColorChanged,
    required this.onShadeChanged,
  });
  final String iconKey;
  final int colorValue;
  final int shade;
  final ValueChanged<String> onIconChanged;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<int> onShadeChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appSurfaceColor(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.icon.toUpperCase(),
            style: TextStyle(color: appMutedText(context), fontSize: 12),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final choice in iconChoices)
                InkWell(
                  onTap: () => onIconChanged(choice),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: choice == iconKey
                          ? Color(colorValue)
                          : appPageColor(context),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      iconFor(choice),
                      size: 23,
                      color: choice == iconKey ? Colors.white : Colors.black54,
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 32),
          Text(
            strings.color.toUpperCase(),
            style: TextStyle(color: appMutedText(context), fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final color in appearanceColors)
                InkWell(
                  onTap: () => onColorChanged(color.toARGB32()),
                  borderRadius: BorderRadius.circular(99),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: color.toARGB32() == colorValue
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: color.toARGB32() == colorValue
                          ? [BoxShadow(color: color, spreadRadius: 2)]
                          : null,
                    ),
                    child: color.toARGB32() == colorValue
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                strings.shade,
                style: TextStyle(color: appMutedText(context), fontSize: 13),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    for (var index = 0; index < 6; index++)
                      Expanded(
                        child: InkWell(
                          onTap: () => onShadeChanged(index),
                          child: Container(
                            height: 34,
                            color: shadedColor(colorValue, index),
                            child: index == shade
                                ? const Icon(
                                    Icons.check,
                                    size: 17,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
