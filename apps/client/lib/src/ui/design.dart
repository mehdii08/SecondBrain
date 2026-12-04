import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

const pageColor = Color(0xFFF5F4FA);
const brandBlue = Color(0xFF1688F5);
const mutedText = Color(0xFF777780);

/// Rounded white action with the broken outline used by empty groups.
class DashedAction extends StatelessWidget {
  const DashedAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedOutlinePainter(),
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
              const Icon(Icons.add, color: brandBlue, size: 23),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF595A60),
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

class DashedIcon extends StatelessWidget {
  const DashedIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedOutlinePainter(radius: 24),
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(icon, size: 37, color: const Color(0xFFCECED1)),
    ),
  );
}

class _DashedOutlinePainter extends CustomPainter {
  _DashedOutlinePainter({this.radius = 20});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = const Color(0xFFD4D4D8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += 7) {
        canvas.drawPath(metric.extractPath(offset, offset + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
      style: const TextStyle(
        color: mutedText,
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
  });
  final String title;
  final VoidCallback onClose;
  final VoidCallback? onSave;
  final VoidCallback? onDelete;
  final IconData? saveIcon;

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
            IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.icon.toUpperCase(),
            style: const TextStyle(color: mutedText, fontSize: 12),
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
                      color: choice == iconKey ? Color(colorValue) : pageColor,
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
            style: const TextStyle(color: mutedText, fontSize: 12),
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
                style: const TextStyle(color: mutedText, fontSize: 13),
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
