import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'models/wedding.dart';
import 'theme/styles.dart';
import 'components/app_bar.dart';
import 'components/header.dart';
import 'components/input.dart';
import 'components/button.dart';
import 'components/toast.dart';

class Setup extends StatefulWidget {
  final Wedding? wedding;

  const Setup({super.key, this.wedding});

  @override
  State<Setup> createState() => _SetupState();
}

class _SetupState extends State<Setup> {
  late final TextEditingController guestsController;
  late final TextEditingController seatsController;
  final seatsFocusNode = FocusNode();
  final buttonFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final wedding = widget.wedding;
    guestsController = TextEditingController(
      text: wedding?.totalGuests.toString(),
    );
    seatsController = TextEditingController(
      text: wedding?.seatsPerTable.toString(),
    );
  }

  @override
  void dispose() {
    guestsController.dispose();
    seatsController.dispose();
    seatsFocusNode.dispose();
    buttonFocusNode.dispose();
    super.dispose();
  }

  int get guests {
    return int.tryParse(guestsController.text.trim(), radix: 10) ?? 0;
  }

  int get seats {
    return int.tryParse(seatsController.text.trim(), radix: 10) ?? 0;
  }

  bool get isValid {
    return guests > 0 && seats > 0 && settingsError == null;
  }

  String? get settingsError => widget.wedding?.settingsError(guests, seats);

  int get tables {
    if (!isValid) {
      return 0;
    }

    return Wedding.requiredTableCount(guests, seats);
  }

  Future<void> saveSettings() async {
    if (!isValid) return;
    FocusScope.of(context).unfocus();

    final newGuests = guests;
    final newSeats = seats;
    final wedding = widget.wedding;
    if (wedding == null) {
      Navigator.pop(
        context,
        Wedding(totalGuests: newGuests, seatsPerTable: newSeats),
      );
      return;
    }

    final impact = wedding.settingsImpact(newGuests, newSeats);
    if (impact.movedGuests > 0 || impact.removedVipTables > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأكيد تعديل إعدادات العرس'),
            content: Text(
              [
                if (impact.movedGuests > 0)
                  'رح يتغيّر مطرح ${impact.movedGuests} من المعازيم.',
                if (impact.removedVipTables > 0)
                  'رح تنشال ${impact.removedVipTables} من طاولات الـ VIP.',
              ].join('\n'),
            ),
            actions: [
              CustomButton(
                label: 'إلغاء',
                outlined: true,
                onPressed: () => Navigator.pop(context, false),
              ),
              CustomButton(
                label: 'أكّد التعديل',
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      );

      if (!mounted || confirmed != true) return;
    }

    wedding.updateSettings(newGuests, newSeats);
    Navigator.pop(context, true);
  }

  Widget numberInput(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return CustomInput(
      label: label,
      icon: icon,
      controller: controller,

      focusNode: controller == seatsController ? seatsFocusNode : null,

      keyboardType: TextInputType.number,
      inputFormatters: widget.wedding == null
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,

      focusedBorderWidth: 2,

      onChanged: (value) {
        setState(() {});
      },

      textInputAction: controller == guestsController
          ? TextInputAction.next
          : TextInputAction.done,

      onSubmitted: (value) {
        if (controller == guestsController) {
          seatsFocusNode.requestFocus();
        } else if (isValid) {
          buttonFocusNode.requestFocus();
        } else {
          FocusScope.of(context).unfocus();
          final error = settingsError;
          if (error != null) {
            AppToast.warning(context, error);
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final editing = widget.wedding != null;
    final error = settingsError;

    return ThemeSwitchingArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,

        appBar: MyAppBar(
          text: editing ? 'عدّل إعدادات العرس' : 'هندسة المعازيم',
        ),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),

              child: SizedBox(
                width: 450,

                child: Directionality(
                  textDirection: TextDirection.rtl,

                  child: Column(
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 65,
                        color: colors.primary,
                      ),

                      const SizedBox(height: 20),

                      Header(
                        title: editing ? 'إعدادات العرس' : 'خلّينا نحسبها صح!',
                        subtitle: editing
                            ? 'عدّل عدد المعازيم والكراسي بكل طاولة.'
                            : 'أول خطوة لعرس بلا مشاكل.',
                        titleStyle: AppTextStyles.setupTitle,
                        subtitleStyle: AppTextStyles.setupSubtitle,
                      ),

                      const SizedBox(height: 30),

                      Container(
                        padding: const EdgeInsets.all(24),

                        decoration: BoxDecoration(
                          color: colors.surface,

                          borderRadius: BorderRadius.circular(25),

                          border: Border.all(color: colors.primary),
                        ),

                        child: Column(
                          children: [
                            numberInput(
                              'قديه عدد يلي رح يشرّفونا؟',
                              Icons.people_outline,
                              guestsController,
                            ),

                            const SizedBox(height: 20),

                            numberInput(
                              'كم كرسي بكل طاولة؟',
                              Icons.chair_outlined,
                              seatsController,
                            ),

                            const SizedBox(height: 25),

                            Text(
                              'عدد الطاولات المطلوبة',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 16,
                              ),
                            ),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),

                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: child,
                                );
                              },

                              child: Text(
                                isValid ? '$tables' : '—',
                                key: ValueKey(tables),

                                style: TextStyle(
                                  fontSize: 38,
                                  color: colors.primary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  error,
                                  style: TextStyle(color: colors.error),
                                ),
                              ),

                            CustomButton(
                              label: editing
                                  ? 'احفظ الإعدادات'
                                  : 'وزّع قبل ما يزعلوا',
                              focusNode: buttonFocusNode,
                              fullWidth: true,

                              padding: const EdgeInsets.all(18),

                              textStyle: AppTextStyles.button.copyWith(
                                fontSize: 16,
                              ),

                              onPressed: isValid ? saveSettings : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
