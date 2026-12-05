import 'package:flutter/material.dart';
import 'components/rings.dart';
import 'dashboard.dart';
import 'theme/colors.dart';
import 'components/route.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  late AnimationController controller;
  bool opening = false;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> openDashboard() async {
    if (opening) return;

    opening = true;

    try {
      await Navigator.push(context, InstantRoute<void>(const Dashboard()));
    } finally {
      opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 280,
                      height: 280,
                      decoration: const BoxDecoration(
                        color: AppColors.selectedTable,
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Rings(animation: controller)),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'عرس بلا زعل',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Rakkas',
                        fontSize: 48,
                        color: AppColors.ivory,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'عرسك، عَ ذوقك!',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'ElMessiri',
                        fontWeight: FontWeight.w600,
                        fontSize: 26,
                        color: AppColors.bronze,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'لأنّ الفرحة بتجمعنا...\n'
                      'والطاولات بتفرّقنا!',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'ElMessiri',
                        fontSize: 20,
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: openDashboard,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.ivory,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.arrow_back_rounded),
                            Flexible(
                              child: Text(
                                'يلا بلا مشاكل',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Alexandria',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            Icon(Icons.favorite_border_rounded),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'LESS DRAMA. MORE LOVE.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 2,
                        color: AppColors.muted,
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
