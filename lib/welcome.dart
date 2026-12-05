import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'components/mascot.dart';
import 'components/theme_switch.dart';
import 'components/route.dart';
import 'dashboard.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool opening = false;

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDark = theme.brightness == Brightness.dark;

    final subtitleColor = isDark
        ? const Color(0xFFFFC3A0)
        : const Color(0xFFB94D38);

    final mutedColor = isDark
        ? const Color(0xFFBDB5C5)
        : const Color(0xFF807887);

    return ThemeSwitchingArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 280,
                            height: 280,
                            child: Mascot(),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            'عرس بلا زعل',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Rakkas',
                              fontSize: 48,
                              color: colors.onSurface,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'عرسك، عَ ذوقك!',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'ElMessiri',
                              fontWeight: FontWeight.w600,
                              fontSize: 26,
                              color: subtitleColor,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'لأنّ الفرحة بتجمعنا...\n'
                            'والطاولات بتفرّقنا!',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'ElMessiri',
                              fontSize: 20,
                              color: mutedColor,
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
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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

                          Text(
                            'LESS DRAMA. MORE LOVE.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 2,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const Positioned(top: 10, right: 16, child: ThemeSwitch()),
            ],
          ),
        ),
      ),
    );
  }
}
