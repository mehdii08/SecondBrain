import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../l10n/app_localizations.dart';
import 'app_settings_scope.dart';
import 'design.dart';

class AppDatePresentation {
  const AppDatePresentation._();

  static bool usesJalali(BuildContext context) =>
      AppSettingsScope.maybeOf(context)?.calendarSystem == 'jalali';

  static bool usesPersianDigits(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'fa';

  static String localizeDigits(BuildContext context, String value) {
    if (!usesPersianDigits(context)) return value;
    const digits = '۰۱۲۳۴۵۶۷۸۹';
    return value.replaceAllMapped(RegExp(r'\d'), (match) {
      return digits[int.parse(match[0]!)];
    });
  }

  static int dayNumber(BuildContext context, DateTime date) =>
      usesJalali(context) ? Jalali.fromDateTime(date).day : date.day;

  static String formatShortDate(BuildContext context, DateTime date) {
    if (!usesJalali(context)) {
      return MaterialLocalizations.of(context).formatShortDate(date);
    }
    final formatter = Jalali.fromDateTime(date).formatter;
    final month = usesPersianDigits(context) ? formatter.mN : formatter.mNFn;
    return usesPersianDigits(context)
        ? '${localizeDigits(context, formatter.d)} $month'
        : '$month ${formatter.d}';
  }

  static String formatMediumDate(BuildContext context, DateTime date) {
    if (!usesJalali(context)) {
      return MaterialLocalizations.of(context).formatMediumDate(date);
    }
    final jalali = Jalali.fromDateTime(date);
    final formatter = jalali.formatter;
    final weekday = _weekdayName(context, date);
    final month = usesPersianDigits(context) ? formatter.mN : formatter.mNFn;
    final day = localizeDigits(context, '${jalali.day}');
    return usesPersianDigits(context)
        ? '$weekday، $day $month'
        : '$weekday, $month $day';
  }

  static String formatFullDate(BuildContext context, DateTime date) {
    if (!usesJalali(context)) {
      return MaterialLocalizations.of(context).formatFullDate(date);
    }
    final jalali = Jalali.fromDateTime(date);
    final formatter = jalali.formatter;
    final weekday = _weekdayName(context, date);
    final month = usesPersianDigits(context) ? formatter.mN : formatter.mNFn;
    final day = localizeDigits(context, '${jalali.day}');
    final year = localizeDigits(context, '${jalali.year}');
    return usesPersianDigits(context)
        ? '$weekday، $day $month $year'
        : '$weekday, $day $month $year';
  }

  static String formatMonthYear(BuildContext context, DateTime date) {
    if (!usesJalali(context)) {
      return MaterialLocalizations.of(context).formatMonthYear(date);
    }
    final jalali = Jalali.fromDateTime(date);
    final formatter = jalali.formatter;
    final month = usesPersianDigits(context) ? formatter.mN : formatter.mNFn;
    return '$month ${localizeDigits(context, '${jalali.year}')}';
  }

  static String weekday(BuildContext context, DateTime date) {
    if (!usesJalali(context)) {
      return MaterialLocalizations.of(context)
          .formatFullDate(date)
          .split(RegExp('[,،]'))
          .first
          .trim();
    }
    final full = MaterialLocalizations.of(context)
        .formatFullDate(date)
        .split(RegExp('[,،]'))
        .first
        .trim();
    if (usesPersianDigits(context)) return full;
    return full.length > 3 ? full.substring(0, 3).toUpperCase() : full;
  }

  static int firstWeekday(BuildContext context) =>
      usesPersianDigits(context) ? DateTime.saturday : DateTime.monday;

  static DateTime weekStart(BuildContext context, DateTime date) {
    final first = firstWeekday(context);
    final offset =
        (date.weekday - first + DateTime.daysPerWeek) % DateTime.daysPerWeek;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: offset));
  }

  static DateTime monthStart(
    BuildContext context,
    DateTime date, {
    int offset = 0,
  }) {
    if (!usesJalali(context)) {
      return DateTime(date.year, date.month + offset, 1);
    }
    return Jalali.fromDateTime(date).withDay(1).addMonths(offset).toDateTime();
  }

  static DateTime shiftMonth(BuildContext context, DateTime date, int offset) =>
      monthStart(context, date, offset: offset);

  static int monthLength(BuildContext context, DateTime monthStart) {
    if (usesJalali(context)) return Jalali.fromDateTime(monthStart).monthLength;
    return DateTime(monthStart.year, monthStart.month + 1, 0).day;
  }

  static bool isSameMonth(
    BuildContext context,
    DateTime date,
    DateTime monthStart,
  ) {
    if (usesJalali(context)) {
      final item = Jalali.fromDateTime(date);
      final month = Jalali.fromDateTime(monthStart);
      return item.year == month.year && item.month == month.month;
    }
    return date.year == monthStart.year && date.month == monthStart.month;
  }

  static String _weekdayName(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context)
          .formatFullDate(date)
          .split(RegExp('[,،]'))
          .first
          .trim();
}

Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
}) {
  if (!AppDatePresentation.usesJalali(context)) {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
    );
  }
  final normalizedFirst = DateTime(
    firstDate.year,
    firstDate.month,
    firstDate.day,
  );
  final normalizedLast = DateTime(lastDate.year, lastDate.month, lastDate.day);
  var selected = DateTime(initialDate.year, initialDate.month, initialDate.day);
  if (selected.isBefore(normalizedFirst)) selected = normalizedFirst;
  if (selected.isAfter(normalizedLast)) selected = normalizedLast;
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _JalaliDatePickerDialog(
      initialDate: selected,
      firstDate: normalizedFirst,
      lastDate: normalizedLast,
      helpText: helpText,
    ),
  );
}

class _JalaliDatePickerDialog extends StatefulWidget {
  const _JalaliDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.helpText,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? helpText;

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late Jalali selected = Jalali.fromDateTime(widget.initialDate);
  late Jalali shownMonth = selected.withDay(1);
  bool choosingYear = false;

  Jalali get first => Jalali.fromDateTime(widget.firstDate);
  Jalali get last => Jalali.fromDateTime(widget.lastDate);

  bool get canGoBack =>
      shownMonth.year > first.year || shownMonth.month > first.month;
  bool get canGoForward =>
      shownMonth.year < last.year || shownMonth.month < last.month;

  String _monthName(Jalali value, bool persian) =>
      persian ? value.formatter.mN : value.formatter.mNFn;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final localizations = MaterialLocalizations.of(context);
    final persian = AppDatePresentation.usesPersianDigits(context);
    final headerText = AppDatePresentation.formatFullDate(
      context,
      selected.toDateTime(),
    );
    final weekdayLabels = List.generate(7, (index) {
      final jalaliWeekday = index + 1;
      final gregorianWeekday = (jalaliWeekday + 4) % 7 + 1;
      return localizations.narrowWeekdays[gregorianWeekday % 7];
    });
    final offset = shownMonth.weekDay - 1;
    final rowCount = ((shownMonth.monthLength + offset) / 7).ceil();
    final firstCell = shownMonth.toDateTime().subtract(Duration(days: offset));
    final years = [for (var year = first.year; year <= last.year; year++) year];

    return Dialog(
      backgroundColor: appSurfaceColor(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  widget.helpText ?? localizations.datePickerHelpText,
                  style: TextStyle(color: appMutedText(context)),
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(headerText, style: TextStyle(fontSize: 28)),
              ),
              const Divider(height: 26),
              Row(
                children: [
                  IconButton(
                    tooltip: localizations.previousMonthTooltip,
                    onPressed: canGoBack
                        ? () => setState(
                            () => shownMonth = shownMonth.addMonths(-1),
                          )
                        : null,
                    icon: Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: choosingYear
                        ? Center(
                            child: DropdownButton<int>(
                              value: shownMonth.year,
                              items: [
                                for (final year in years)
                                  DropdownMenuItem(
                                    value: year,
                                    child: Text(
                                      AppDatePresentation.localizeDigits(
                                        context,
                                        '$year',
                                      ),
                                    ),
                                  ),
                              ],
                              onChanged: (year) {
                                if (year == null) return;
                                setState(() {
                                  var month = shownMonth.month;
                                  if (year == first.year &&
                                      month < first.month) {
                                    month = first.month;
                                  }
                                  if (year == last.year && month > last.month) {
                                    month = last.month;
                                  }
                                  shownMonth = Jalali(year, month);
                                  choosingYear = false;
                                });
                              },
                            ),
                          )
                        : TextButton(
                            onPressed: () =>
                                setState(() => choosingYear = true),
                            child: Text(
                              '${_monthName(shownMonth, persian)} ${AppDatePresentation.localizeDigits(context, '${shownMonth.year}')}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                              ),
                            ),
                          ),
                  ),
                  IconButton(
                    tooltip: localizations.nextMonthTooltip,
                    onPressed: canGoForward
                        ? () => setState(
                            () => shownMonth = shownMonth.addMonths(1),
                          )
                        : null,
                    icon: Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final label in weekdayLabels)
                    Expanded(
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(color: appMutedText(context)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (var row = 0; row < rowCount; row++)
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      for (var column = 0; column < 7; column++)
                        Expanded(
                          child: _dayCell(
                            context,
                            firstCell.add(Duration(days: row * 7 + column)),
                            shownMonth,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(strings.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      selected.toGregorian().toDateTime(),
                    ),
                    child: Text(strings.ok),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayCell(BuildContext context, DateTime date, Jalali month) {
    final jalaliDate = Jalali.fromDateTime(date);
    final sameMonth =
        jalaliDate.year == month.year && jalaliDate.month == month.month;
    final disabled =
        jalaliDate.compareTo(first) < 0 || jalaliDate.compareTo(last) > 0;
    final isSelected =
        jalaliDate.year == selected.year &&
        jalaliDate.month == selected.month &&
        jalaliDate.day == selected.day;
    final isToday =
        date.year == DateTime.now().year &&
        date.month == DateTime.now().month &&
        date.day == DateTime.now().day;
    return InkWell(
      onTap: !sameMonth || disabled
          ? null
          : () => setState(() => selected = jalaliDate),
      customBorder: const CircleBorder(),
      child: Center(
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isSelected ? brandBlue : null,
            shape: BoxShape.circle,
            border: isToday && !isSelected
                ? Border.all(color: brandBlue)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            AppDatePresentation.localizeDigits(context, '${jalaliDate.day}'),
            style: TextStyle(
              color: disabled
                  ? appMutedText(context).withValues(alpha: .35)
                  : !sameMonth
                  ? appMutedText(context).withValues(alpha: .5)
                  : isSelected
                  ? Colors.white
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
