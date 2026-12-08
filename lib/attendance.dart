import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:flutter/material.dart';
import 'components/app_bar.dart';
import 'components/button.dart';
import 'components/counter_card.dart';
import 'components/input.dart';
import 'components/toast.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'theme/colors.dart';
import 'theme/styles.dart';

enum _AttendanceFilter {
  all('الكل'),
  arrived('وصلوا'),
  pending('بعدن بالطريق');

  final String label;

  const _AttendanceFilter(this.label);
}

class Attendance extends StatefulWidget {
  final Wedding wedding;

  const Attendance({super.key, required this.wedding});

  @override
  State<Attendance> createState() => _AttendanceState();
}

class _AttendanceState extends State<Attendance> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final searchController = TextEditingController();
  _AttendanceFilter filter = _AttendanceFilter.all;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Guest> get matchingGuests {
    final query = searchController.text.trim().toLowerCase();
    final tableQuery = query.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
      final digit = match[0]!.codeUnitAt(0);
      return (digit - (digit >= 0x06F0 ? 0x06F0 : 0x0660)).toString();
    });
    final number = RegExp(
      r'^(?:طاولة\s*(?:رقم\s*)?)?([0-9]+)$',
    ).firstMatch(tableQuery)?.group(1);
    final tableNumber = int.tryParse(number ?? '');

    return widget.wedding.registeredGuests.where((guest) {
      final statusMatches = switch (filter) {
        _AttendanceFilter.all => true,
        _AttendanceFilter.arrived => guest.hasArrived,
        _AttendanceFilter.pending => !guest.hasArrived,
      };
      return statusMatches &&
          (guest.name.toLowerCase().contains(query) ||
              guest.group.toLowerCase().contains(query) ||
              (tableNumber != null && guest.tableNumber == tableNumber));
    }).toList();
  }

  void changeArrival(Guest guest) {
    final arrived = !guest.hasArrived;
    if (!widget.wedding.setGuestArrival(guest, arrived)) return;

    setState(() {});
    if (arrived) {
      AppToast.success(context, 'تسجّل الوصول! يا أهلا وسهلا.');
    } else {
      AppToast.info(context, 'لغينا تسجيل الوصول.');
    }
  }

  Widget counters(int registered, int arrived, int pending) {
    final colors = Theme.of(context).colorScheme;
    final cards = [
      ('كل المعازيم', registered, colors.primary),
      ('وصلوا', arrived, colors.secondary),
      ('بعدن بالطريق', pending, colors.onSurface),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 200;
        return Flex(
          direction: narrow ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: narrow
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.center,
          spacing: 8,
          children: [
            for (final (label, value, color) in cards)
              if (narrow)
                CounterCard(label: label, value: value, numberColor: color)
              else
                Expanded(
                  child: CounterCard(
                    label: label,
                    value: value,
                    width: null,
                    numberColor: color,
                  ),
                ),
          ],
        );
      },
    );
  }

  Widget attendanceProgress(double progress) {
    final colors = Theme.of(context).colorScheme;
    final percentage = '${(progress * 100).round()}%';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                'قديش شرّفونا؟',
                style: AppTextStyles.goldText.copyWith(color: colors.onSurface),
              ),
              Text(percentage, style: TextStyle(color: colors.onSurface)),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            builder: (context, value, child) => LinearProgressIndicator(
              value: value,
              semanticsLabel: 'قديش شرّفونا؟',
              semanticsValue: percentage,
              color: colors.secondary,
              backgroundColor: colors.outlineVariant,
              borderRadius: BorderRadius.circular(8),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget guestCard(Guest guest) {
    final colors = Theme.of(context).colorScheme;
    final arrived = guest.hasArrived;
    final statusColor = arrived ? colors.secondary : AppColors.selectedTable;
    return Card(
      key: ValueKey(guest.id),
      margin: const EdgeInsets.only(top: 10),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 460;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guest.name,
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: colors.onSurface,
                    fontSize: 20,
                  ),
                ),
                Text(
                  'طاولة رقم ${guest.tableNumber} • '
                  '${guest.group.isEmpty ? 'بلا مجموعة' : guest.group}',
                  style: AppTextStyles.body.copyWith(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      arrived ? 'واصل' : 'بعده ما وصل',
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            );
            final action = CustomButton(
              label: arrived ? 'إلغاء الوصول' : 'وصل!',
              icon: arrived ? Icons.undo : Icons.check,
              outlined: arrived,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              onPressed: () => changeArrival(guest),
            );
            if (wide) {
              return Row(
                spacing: 12,
                children: [
                  Expanded(child: details),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.45,
                    ),
                    child: action,
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                details,
                Align(alignment: AlignmentDirectional.centerEnd, child: action),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final attendance = widget.wedding.attendance;
    final results = matchingGuests;

    return ThemeSwitchingArea(
      child: Scaffold(
        key: scaffoldKey,
        appBar: MyAppBar(text: 'مين شرّفنا؟'),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: 1 + (results.isEmpty ? 1 : results.length),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          Text(
                            'الفرحة ما بتكمل إلا بالمعازيم!',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          counters(
                            attendance.registered,
                            attendance.arrived,
                            attendance.pending,
                          ),
                          attendanceProgress(attendance.progress),
                          CustomInput(
                            label: 'فتّش عن معزوم',
                            hint: 'الاسم، المجموعة، أو رقم الطاولة',
                            controller: searchController,
                            icon: Icons.search,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => setState(() {}),
                            suffixIcon: searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'امسح البحث',
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final option in _AttendanceFilter.values)
                                ChoiceChip(
                                  label: Text(option.label),
                                  selected: option == filter,
                                  onSelected: (_) =>
                                      setState(() => filter = option),
                                ),
                            ],
                          ),
                        ],
                      );
                    }
                    if (results.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          attendance.registered == 0
                              ? 'بعد ما سجّلنا معازيم. بلّشي بهندسة المعازيم!'
                              : 'ما لقينا معازيم بهالبحث.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      );
                    }
                    return guestCard(results[index - 1]);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
