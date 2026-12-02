import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/wedding.dart';
import 'theme/colors.dart';
import 'theme/styles.dart';
import 'components/app_bar.dart';
import 'components/header.dart';
import 'components/input.dart';
import 'components/button.dart';

class Setup extends StatefulWidget {
  const Setup({super.key});

  @override
  State<Setup> createState() => _SetupState();
}

class _SetupState extends State<Setup> {
  final guestsController = TextEditingController();
  final seatsController = TextEditingController();
  final seatsFocusNode = FocusNode();
  final buttonFocusNode = FocusNode();

  @override
  void dispose() {
    guestsController.dispose();
    seatsController.dispose();
    seatsFocusNode.dispose();
    buttonFocusNode.dispose();
    super.dispose();
  }

  int get guests {
    return int.tryParse(guestsController.text) ?? 0;
  }

  int get seats {
    return int.tryParse(seatsController.text) ?? 0;
  }

  bool get isValid {
    return guests > 0 && seats > 0;
  }

  int get tables {
    if (!isValid) {
      return 0;
    }

    return (guests / seats).ceil();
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
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MyAppBar(text: 'هندسة المعازيم'),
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
                    const Icon(
                      Icons.assignment_outlined,
                      size: 65,
                      color: AppColors.gold,
                    ),

                    const SizedBox(height: 20),

                    const Header(
                      title: 'خلّينا نحسبها صح!',
                      subtitle: 'أول خطوة لعرس بلا مشاكل.',
                      titleStyle: AppTextStyles.setupTitle,
                      subtitleStyle: AppTextStyles.setupSubtitle,
                    ),

                    const SizedBox(height: 30),

                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: AppColors.gold),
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

                          const Text(
                            'عدد الطاولات المطلوبة',
                            style: TextStyle(
                              color: AppColors.muted,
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
                              style: const TextStyle(
                                fontSize: 38,
                                color: AppColors.gold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          CustomButton(
                            label: 'وزّع قبل ما يزعلوا',
                            focusNode: buttonFocusNode,
                            fullWidth: true,
                            padding: const EdgeInsets.all(18),
                            disabledBackgroundColor: AppColors.disabledGold,
                            disabledForegroundColor: AppColors.ivory,
                            textStyle: AppTextStyles.button.copyWith(
                              fontSize: 16,
                            ),
                            onPressed: isValid
                                ? () {
                                    FocusScope.of(context).unfocus();

                                    Navigator.pop(
                                      context,
                                      Wedding(
                                        totalGuests: guests,
                                        seatsPerTable: seats,
                                      ),
                                    );
                                  }
                                : null,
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
    );
  }
}
