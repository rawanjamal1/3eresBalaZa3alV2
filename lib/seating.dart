import 'package:flutter/material.dart';
import 'components/table_card.dart';
import 'components/pdf_export.dart';
import 'models/guest.dart';
import 'models/wedding.dart';
import 'components/input.dart';
import 'theme/colors.dart';
import 'theme/styles.dart';
import 'components/counter_card.dart';
import 'components/button.dart';
import 'components/guest_card.dart';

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

  int get totalSeated => wedding.totalSeated;

  int get remaining => wedding.remaining;

  double get progress => wedding.progress;

  void focusGuestInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !guestPopupOpen) return;

      guestFocusNode.requestFocus();
    });
  }

  void addGuest({bool smart = false}) {
    final firstName = guestController.text.trim();
    final lastName = lastNameController.text.trim();
    final name = '$firstName $lastName';
    final group = groupController.text.trim();

    final currentTable = smart
        ? wedding.findBestTable(group)
        : wedding.tables[selectedTable - 1];

    if (currentTable == null) {
      showMessage('ما في مطرح متاح بطاولة عادية!');
      return;
    }

    if (firstName.isEmpty) {
      showMessage('ضروري تكتب اسم المعزوم!');
      guestFocusNode.requestFocus();
      return;
    }

    if (lastName.isEmpty) {
      showMessage('ضروري تكتب شهرة المعزوم!');
      lastNameFocusNode.requestFocus();
      return;
    }

    for (final table in wedding.tables) {
      for (final guest in table.guests) {
        if (guest.name.toLowerCase() == name.toLowerCase()) {
          showMessage(
            'هالمعزوم قاعد عالطاولة رقم ${table.number}، بدّك تقعده مطرحين؟ 😂',
          );
          return;
        }
      }
    }

    if (currentTable.isFull) {
      showMessage('الطاولة فلّت! اختار طاولة تانية.');
      return;
    }

    if (wedding.remaining <= 0) {
      showMessage('كل المعازيم صار عندن مطرح!');
      return;
    }

    setState(() {
      final guest = Guest(
        id: wedding.nextGuestId++,
        name: name,
        group: group,
        tableNumber: currentTable.number,
      );

      currentTable.guests.add(guest);
      selectedTable = currentTable.number;
      wedding.undoAction = () {
        currentTable.guests.remove(guest);
        guest.tableNumber = null;
      };

      if (!smart && currentTable.isFull && wedding.remaining > 0) {
        final currentIndex = selectedTable - 1;

        for (int i = 1; i < wedding.tables.length; i++) {
          final nextIndex = (currentIndex + i) % wedding.tables.length;

          if (!wedding.tables[nextIndex].isFull) {
            selectedTable = nextIndex + 1;
            break;
          }
        }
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
    final oldName = guest.name;
    final oldGroup = guest.group;

    final parts = guest.name.trim().split(RegExp(r'\s+'));

    final firstController = TextEditingController(text: parts.first);

    final lastController = TextEditingController(text: parts.skip(1).join(' '));

    final editGroupController = TextEditingController(text: guest.group);

    final formKey = GlobalKey<FormState>();

    final route = DialogRoute<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'بدنا نعدّل شي؟',
            textAlign: TextAlign.center,
            style: AppTextStyles.goldText,
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomInput(
                      label: 'الاسم الأول',
                      controller: firstController,
                      requiredField: true,
                    ),

                    const SizedBox(height: 12),

                    CustomInput(
                      label: 'الشهرة',
                      controller: lastController,
                      requiredField: true,
                    ),

                    const SizedBox(height: 12),

                    CustomInput(
                      label: 'المجموعة (اختياري)',
                      controller: editGroupController,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('إلغاء', style: AppTextStyles.goldText),
            ),

            CustomButton(
              label: 'احفظ التعديل',
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
            ),
          ],
        );
      },
    );

    final confirmed = await Navigator.of(
      context,
      rootNavigator: true,
    ).push(route);

    await route.completed;

    final newName =
        '${firstController.text.trim()} '
        '${lastController.text.trim()}';

    final newGroup = editGroupController.text.trim();

    firstController.dispose();
    lastController.dispose();
    editGroupController.dispose();

    if (!mounted || confirmed != true) return;

    for (final table in wedding.tables) {
      for (final otherGuest in table.guests) {
        if (otherGuest.id != guest.id &&
            otherGuest.name.toLowerCase() == newName.toLowerCase()) {
          showMessage('هالاسم موجود من قبل!');
          return;
        }
      }
    }

    setState(() {
      guest.name = newName;
      guest.group = newGroup;

      wedding.undoAction = () {
        guest.name = oldName;
        guest.group = oldGroup;
      };
    });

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
          backgroundColor: AppColors.surface,
          title: const Text(
            'متأكّد بدك تشيل المعزوم؟',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.goldText,
          ),
          content: Text(name, style: AppTextStyles.body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('تراجع'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'إلغاء حجز الكرسي',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      final removedGuest = currentGuests.removeAt(index);
      final oldTableNumber = removedGuest.tableNumber;

      removedGuest.tableNumber = null;

      wedding.undoAction = () {
        currentGuests.insert(index, removedGuest);
        removedGuest.tableNumber = oldTableNumber;
      };
    });

    showMessage('صار في كرسي فاضي!');
  }

  Future<void> moveGuest(int index) async {
    final source = selectedTable - 1;
    final guest = wedding.tables[source].guests[index];

    final availableTables = <int>[];

    for (int i = 0; i < wedding.tables.length; i++) {
      if (i != source && !wedding.tables[i].isFull) {
        availableTables.add(i);
      }
    }

    if (availableTables.isEmpty) {
      showMessage('ما في مطرح بطاولة تانية!');
      return;
    }

    final target = await showDialog<int>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'بدنا نغيّرله مطرح؟',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.goldText,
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
                  style: AppTextStyles.body,
                ),
              ),
          ],
        );
      },
    );

    if (!mounted || target == null) return;

    setState(() {
      wedding.tables[source].guests.remove(guest);
      wedding.tables[target].guests.add(guest);

      guest.tableNumber = wedding.tables[target].number;
      wedding.undoAction = () {
        wedding.tables[target].guests.remove(guest);
        wedding.tables[source].guests.insert(index, guest);
        guest.tableNumber = source + 1;
      };
    });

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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.gold),
        ),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('طاولة VIP', style: AppTextStyles.goldText),
              secondary: const Icon(
                Icons.workspace_premium_outlined,
                color: AppColors.gold,
              ),
              activeColor: AppColors.gold,
              value: currentTable.isVip,
              onChanged: (value) {
                setState(() {
                  currentTable.isVip = value;
                });
              },
            ),
            Text(
              'معازيم الطاولة $selectedTable',
              style: AppTextStyles.sectionTitle,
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
              const Text(
                'بعد ما حدا قعد عهالطاولة.',
                style: AppTextStyles.mutedText,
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
              ), // Card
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
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.95, end: 1.0),
              duration: Duration.zero,
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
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
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.gold,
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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('قديش خلّصنا؟', style: AppTextStyles.body),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(color: AppColors.gold, fontSize: 22),
                ),
              ],
            ),

            const SizedBox(height: 15),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: AppColors.background,
                color: AppColors.turquoise,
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
              style: const TextStyle(color: AppColors.gold, fontSize: 13),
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
    return Scaffold(
      backgroundColor: AppColors.background,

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
                            child: AppBar(
                              primary: false,
                              title: const Text('قاعة العرس'),
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.gold,
                            ),
                          ),

                          const SizedBox(height: 15),
                          const Text(
                            'كل واحد إلو مطرح!',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heading,
                          ),

                          const Text(
                            'اختار طاولة وبلّش وزّع المعازيم',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.goldText,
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
                                numberColor: AppColors.turquoise,
                              ),

                              CounterCard(
                                label: 'بعدن ناطرين',
                                value: remaining,
                                numberColor: AppColors.ivory,
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          Text(
                            '${wedding.tableCount} طاولات • ${widget.seats} كراسي بكل طاولة',
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 15),

                          progressBar(),
                          const SizedBox(height: 10),

                          TextButton.icon(
                            onPressed: wedding.canUndo ? undoLastAction : null,
                            icon: const Icon(Icons.undo),
                            label: const Text('تراجع عن آخر تعديل'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.gold,
                              disabledForegroundColor: AppColors.border,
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
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.background,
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
            ), // SingleChildScrollView

            if (guestPopupOpen) guestPopup(),
          ],
        ), // Stack
      ), // SafeArea
    ); // Scaffold// Scaffold
  }
}
