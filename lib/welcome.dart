import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'components/button.dart';
import 'components/mascot.dart';
import 'components/theme_switch.dart';
import 'components/route.dart';
import 'dashboard.dart';

class Welcome extends StatefulWidget {
  final Widget mascot;

  const Welcome({super.key, this.mascot = const Mascot()});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool opening = false;

  Future<void> openDashboard() async {
    if (opening) return;

    opening = true;

    try {
      await Navigator.push(
        context,
        InstantRoute<void>(Dashboard(mascot: widget.mascot)),
      );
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
        key: scaffoldKey,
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
                          SizedBox(
                            width: 280,
                            height: 280,
                            child: widget.mascot,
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
                            height: 58,
                            child: CustomButton(
                              label: 'يلا بلا مشاكل',
                              onPressed: openDashboard,
                              icon: Icons.arrow_back_rounded,
                              trailingIcon: Icons.favorite_border_rounded,
                              fullWidth: true,
                              padding: null,
                              borderRadius: 20,
                              elevation: 0,
                              textStyle: const TextStyle(
                                fontFamily: 'Alexandria',
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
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
