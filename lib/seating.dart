import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'components/table_card.dart';
import 'components/pdf_export.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'components/input.dart';
import 'components/app_bar.dart';
import 'theme/styles.dart';
import 'components/counter_card.dart';
import 'components/button.dart';
import 'components/guest_card.dart';
import 'components/header.dart';
import 'components/edit_dialog.dart';
import 'components/route.dart';
import 'setup.dart';

class Seating extends StatefulWidget {
  final Wedding wedding;
  final int initialTable;
  final bool openInitialPopup;

  const Seating({
    super.key,
    required this.wedding,
    this.initialTable = 1,
    this.openInitialPopup = false,
  });

  int get guests => wedding.totalGuests;
  int get seats => wedding.seatsPerTable;

  @override
  State<Seating> createState() => _SeatingState();
}

class _SeatingState extends State<Seating> {
  int selectedTable = 1;
  final guestController = TextEditingController();
  final lastNameController = TextEditingController();
  final lastNameFocusNode = FocusNode();
  final groupController = TextEditingController();
  final groupFocusNode = FocusNode();
  final bookingFocusNode = FocusNode();
  final guestFocusNode = FocusNode();
  bool guestPopupOpen = false;

  late final Wedding wedding;

  @override
  void initState() {
    super.initState();

    wedding = widget.wedding;
    selectedTable = widget.initialTable;
    guestPopupOpen = widget.openInitialPopup;
  }

  @override
  void dispose() {
    guestController.dispose();
    lastNameController.dispose();
    lastNameFocusNode.dispose();
    groupController.dispose();
    groupFocusNode.dispose();
    bookingFocusNode.dispose();
    guestFocusNode.dispose();
    super.dispose();
  }

  ColorScheme get colors => Theme.of(context).colorScheme;

  Color get background => Theme.of(context).scaffoldBackgroundColor;

  int get totalSeated => wedding.totalSeated;

  int get remaining => wedding.remaining;

  double get progress => wedding.progress;

  Future<void> editWeddingSettings() async {
    FocusScope.of(context).unfocus();
    final saved = await Navigator.push<bool>(
      context,
      InstantRoute<bool>(Setup(wedding: wedding)),
    );
    if (!mounted || saved != true) return;

    setState(() {
      selectedTable = selectedTable.clamp(1, wedding.tableCount);
    });
  }

  void focusGuestInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !guestPopupOpen) return;

      guestFocusNode.requestFocus();
    });
  }

  void addGuest({bool smart = false}) {
    final firstName = guestController.text.trim();
    final lastName = lastNameController.text.trim();
    final group = groupController.text.trim();

    final currentTable = smart
        ? wedding.findBestTable(group)
        : wedding.tables[selectedTable - 1];

    if (currentTable == null) {
      showMessage('ما في مطرح متاح بطاولة عادية!');
      return;
    }

    final error = wedding.addGuest(
      table: currentTable,
      firstName: firstName,
      lastName: lastName,
      group: group,
    );

    if (error != null) {
      showMessage(error);

      if (firstName.isEmpty) {
        guestFocusNode.requestFocus();
      } else if (lastName.isEmpty) {
        lastNameFocusNode.requestFocus();
      }

      return;
    }

    setState(() {
      selectedTable = currentTable.number;

      if (!smart && currentTable.isFull && wedding.remaining > 0) {
        selectedTable = wedding.nextAvailableTableNumber(selectedTable);
      }
    });

    guestController.clear();
    lastNameController.clear();
    focusGuestInput();
  }

  void undoLastAction() {
    if (!wedding.canUndo) return;

    setState(() {
      wedding.undo();
    });

    showMessage('رجّعنا الوضع متل ما كان!');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textDirection: TextDirection.rtl)),
    );
  }

  Future<void> editGuest(Guest guest) async {
    final result = await showDialog<EditData>(
      context: context,
      builder: (context) {
        return EditDialog(guest: guest);
      },
    );

    if (!mounted || result == null) return;

    final error = wedding.editGuest(
      guest,
      result.firstName,
      result.lastName,
      result.group,
    );

    if (error != null) {
      showMessage(error);
      return;
    }

    setState(() {});

    showMessage('عدّلنا المعلومات بلا زعل!');
  }

  Future<void> removeGuest(int index) async {
    final currentTable = wedding.tables[selectedTable - 1];

    final currentGuests = currentTable.guests;
    final name = currentGuests[index].name;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colors.surface,

          title: Text(
            'متأكّد بدك تشيل المعزوم؟',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.goldText.copyWith(color: colors.primary),
          ),

          content: Text(
            name,
            style: AppTextStyles.body.copyWith(color: colors.onSurface),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('تراجع'),
            ),

            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'إلغاء حجز الكرسي',
                style: TextStyle(color: colors.error),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      wedding.removeGuest(currentTable, index);
    });

    showMessage('صار في كرسي فاضي!');
  }

  Future<void> moveGuest(int index) async {
    final source = selectedTable - 1;
    final guest = wedding.tables[source].guests[index];

    final availableTables = wedding.availableTableIndexes(source);

    if (availableTables.isEmpty) {
      showMessage('ما في مطرح بطاولة تانية!');
      return;
    }

    final target = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          backgroundColor: colors.surface,

          title: Text(
            'بدنا نغيّرله مطرح؟',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.goldText.copyWith(color: colors.primary),
          ),

          children: [
            for (final table in availableTables)
              SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(context, table);
                },

                child: Text(
                  'طاولة ${table + 1} — '
                  '${wedding.tables[table].occupied}/${wedding.tables[table].capacity}',
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.body.copyWith(color: colors.onSurface),
                ),
              ),
          ],
        );
      },
    );

    if (!mounted || target == null) return;

    final moved = wedding.moveGuest(source, target, guest);

    if (!moved) {
      showMessage('ما في مطرح بطاولة تانية!');
      return;
    }

    setState(() {});

    showMessage('نقلناه عالطاولة رقم ${target + 1}!');
  }

  void closeGuestPopup() {
    FocusScope.of(context).unfocus();

    setState(() {
      guestPopupOpen = false;
    });
  }

  Widget guestPanel() {
    final currentTable = wedding.tables[selectedTable - 1];

    final currentGuests = currentTable.guests;

    return Center(
      child: Container(
        width: 450,
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.primary),
        ),

        child: Column(
          children: [
            SwitchListTile(
              title: Text(
                'طاولة VIP',
                style: AppTextStyles.goldText.copyWith(color: colors.primary),
              ),

              secondary: Icon(
                Icons.workspace_premium_outlined,
                color: colors.primary,
              ),

              activeThumbColor: colors.primary,

              value: currentTable.isVip,

              onChanged: (value) {
                setState(() {
                  currentTable.isVip = value;
                });
              },
            ),

            Text(
              'معازيم الطاولة $selectedTable',
              style: AppTextStyles.sectionTitle.copyWith(color: colors.primary),
            ),

            const SizedBox(height: 15),

            CustomInput(
              label: 'الاسم الأول (إجباري)',
              controller: guestController,
              focusNode: guestFocusNode,
              requiredField: true,
              icon: Icons.person_outline,

              onSubmitted: (value) {
                lastNameFocusNode.requestFocus();
              },
            ),

            const SizedBox(height: 12),

            CustomInput(
              label: 'الشهرة (إجباري)',
              controller: lastNameController,
              focusNode: lastNameFocusNode,
              requiredField: true,
              icon: Icons.person_outline,

              onSubmitted: (value) {
                groupFocusNode.requestFocus();
              },
            ),

            const SizedBox(height: 12),

            CustomInput(
              label: 'العيلة أو المجموعة (اختياري)',
              controller: groupController,
              focusNode: groupFocusNode,
              icon: Icons.groups_outlined,
              textInputAction: TextInputAction.done,

              onSubmitted: (value) {
                bookingFocusNode.requestFocus();
              },
            ),

            const SizedBox(height: 15),

            CustomButton(
              label: 'احجزله كرسي',
              onPressed: addGuest,
              focusNode: bookingFocusNode,
              fullWidth: true,
            ),

            const SizedBox(height: 15),

            CustomButton(
              label: 'اختارله مطرح بذكاء',
              icon: Icons.auto_awesome,
              outlined: true,
              fullWidth: true,
              padding: const EdgeInsets.all(15),

              onPressed: () {
                addGuest(smart: true);
              },
            ),

            if (currentGuests.isEmpty)
              Text(
                'بعد ما حدا قعد عهالطاولة.',
                style: AppTextStyles.mutedText.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

            for (int i = 0; i < currentGuests.length; i++)
              GuestCard(
                guest: currentGuests[i],

                onEdit: () {
                  editGuest(currentGuests[i]);
                },

                onMove: () {
                  moveGuest(i);
                },

                onDelete: () {
                  removeGuest(i);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget guestPopup() {
    return Positioned.fill(
      child: Stack(
        children: [
          ModalBarrier(
            color: Colors.black.withAlpha(180),
            dismissible: true,
            onDismiss: closeGuestPopup,
          ),

          Center(
            child: Material(
              type: MaterialType.transparency,

              child: Directionality(
                textDirection: TextDirection.rtl,

                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),

                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        Align(
                          alignment: Alignment.centerLeft,

                          child: IconButton(
                            onPressed: closeGuestPopup,

                            icon: Icon(
                              Icons.close,
                              color: colors.primary,
                              size: 28,
                            ),

                            tooltip: 'إغلاق',
                          ),
                        ),

                        guestPanel(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget progressBar() {
    return Center(
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),

        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  'قديش خلّصنا؟',
                  style: AppTextStyles.body.copyWith(color: colors.onSurface),
                ),

                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(color: colors.primary, fontSize: 22),
                ),
              ],
            ),

            const SizedBox(height: 15),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: background,
                color: colors.secondary,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              remaining == 0
                  ? 'كل واحد صار إلو مطرح... عرس بلا زعل! 🎉'
                  : totalSeated == 0
                  ? 'يلا نبلّش قبل ما يزعلوا!'
                  : 'شوي شوي ومنخلّص بلا زعل! 😂',

              textAlign: TextAlign.center,

              style: TextStyle(color: colors.primary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget tablesGrid() {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;

        final columns = width < 400
            ? (width >= 340 ? 2 : 1)
            : (width / 200).floor().clamp(1, 5).toInt();

        final cardWidth = (width / columns - 12).clamp(0.0, 200.0).toDouble();

        final rowCount = (wedding.tableCount / columns).ceil();

        return SliverFixedExtentList(
          itemExtent: 202,

          delegate: SliverChildBuilderDelegate((context, row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  for (
                    int index = row * columns;
                    index < (row + 1) * columns && index < wedding.tableCount;
                    index++
                  )
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),

                      child: SizedBox(
                        width: cardWidth,
                        height: 190,

                        child: TableCard(
                          number: index + 1,
                          seats: widget.seats,

                          occupied: wedding.tables[index].occupied,

                          isVip: wedding.tables[index].isVip,

                          selected: selectedTable == index + 1,

                          onTap: () {
                            if (selectedTable != index + 1) {
                              guestController.clear();
                              lastNameController.clear();
                            }

                            setState(() {
                              selectedTable = index + 1;
                              guestPopupOpen = true;
                            });

                            focusGuestInput();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          }, childCount: rowCount),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ThemeSwitchingArea(
      child: Scaffold(
        backgroundColor: background,

        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,

            children: [
              Directionality(
                textDirection: TextDirection.rtl,

                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),

                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,

                              child: MyAppBar(
                                text: 'قاعة العرس',
                                primary: false,
                              ),
                            ),

                            const SizedBox(height: 15),

                            const Header(
                              title: 'كل واحد إلو مطرح!',
                              subtitle: 'اختار طاولة وبلّش وزّع المعازيم',
                            ),

                            const SizedBox(height: 20),

                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,

                              children: [
                                CounterCard(
                                  label: 'كل المعازيم',
                                  value: widget.guests,
                                ),

                                CounterCard(
                                  label: 'صار عندن مطرح',
                                  value: totalSeated,
                                  numberColor: colors.secondary,
                                ),

                                CounterCard(
                                  label: 'بعدن ناطرين',
                                  value: remaining,
                                  numberColor: colors.onSurface,
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            Text(
                              '${wedding.tableCount} طاولات • '
                              '${widget.seats} كراسي بكل طاولة',

                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 14,
                              ),
                            ),

                            const SizedBox(height: 15),

                            progressBar(),

                            const SizedBox(height: 10),

                            CustomButton(
                              label: 'عدّل إعدادات العرس',
                              icon: Icons.settings_outlined,
                              outlined: true,
                              onPressed: editWeddingSettings,
                            ),

                            TextButton.icon(
                              onPressed: wedding.canUndo
                                  ? undoLastAction
                                  : null,

                              icon: const Icon(Icons.undo),

                              label: const Text('تراجع عن آخر تعديل'),

                              style: TextButton.styleFrom(
                                foregroundColor: colors.primary,

                                disabledForegroundColor: colors.outlineVariant,
                              ),
                            ),

                            const SizedBox(height: 15),

                            ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  await exportWeddingPdf(
                                    guests: widget.guests,
                                    seats: widget.seats,

                                    guestsByTable: wedding.tables
                                        .map(
                                          (table) => table.guests
                                              .map((guest) => guest.name)
                                              .toList(),
                                        )
                                        .toList(),
                                  );
                                } catch (e) {
                                  if (!mounted) return;

                                  showMessage(
                                    'ما زبط تحميل الملف، جرّب مرة تانية!',
                                  );

                                  debugPrint('$e');
                                }
                              },

                              icon: const Icon(Icons.picture_as_pdf_outlined),

                              label: const Text(
                                'Export PDF',
                                style: AppTextStyles.button,
                              ),

                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,

                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 16,
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),

                      sliver: tablesGrid(),
                    ),
                  ],
                ),
              ),

              if (guestPopupOpen) guestPopup(),
            ],
          ),
        ),
      ),
    );
  }
}
