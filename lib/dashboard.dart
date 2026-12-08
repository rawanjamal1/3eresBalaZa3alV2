import 'package:flutter/material.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'attendance.dart';
import 'setup.dart';
import 'models/wedding.dart';
import 'seating.dart';
import 'guest_list.dart';
import 'components/app_bar.dart';
import 'components/dashboard_hero.dart';
import 'components/feature.dart';
import 'components/category.dart';
import 'components/theme_switch.dart';
import 'theme/colors.dart';
import 'components/route.dart';
import 'components/toast.dart';

class Dashboard extends StatefulWidget {
  final Widget mascot;

  const Dashboard({
    super.key,
    this.mascot = const Icon(Icons.favorite_border_rounded),
  });

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  // Keep the live page mounted as ThemeSwitchingArea moves it into its overlay.
  final scaffoldKey = GlobalKey<ScaffoldState>();
  Wedding? wedding;

  Future<void> openSeating() async {
    if (wedding == null) {
      final result = await Navigator.push<Wedding>(
        context,
        InstantRoute<Wedding>(const Setup()),
      );

      if (!mounted || result == null) return;

      setState(() {
        wedding = result;
      });
    }

    await openPage(Seating(wedding: wedding!));
  }

  Future<void> openGuestList() async {
    if (wedding == null) {
      AppToast.warning(context, 'بلّشي بهندسة المعازيم أول شي!');

      return;
    }

    await openPage(GuestList(wedding: wedding!));
  }

  Future<void> openPage(Widget page) async {
    await Navigator.push(context, InstantRoute<void>(page));
    if (mounted) setState(() {});
  }

  Future<void> openAttendance() async {
    final currentWedding = wedding;
    if (currentWedding == null) {
      AppToast.warning(context, 'جهّزي العرس أول شي لنسجّل مين وصل!');
      return;
    }

    await openPage(Attendance(wedding: currentWedding));
  }

  Widget featureGroups(BuildContext context, {required bool wide}) {
    final colors = Theme.of(context).colorScheme;
    final guests = Category(
      number: '01',
      title: 'المعازيم',
      leadCard: Feature(
        title: 'هندسة المعازيم',
        subtitle: 'Seating Planner',
        icon: Icons.event_seat_outlined,
        featured: true,
        onTap: openSeating,
      ),
      cards: [
        Feature(
          title: 'لائحة المعازيم',
          subtitle: 'Guest Management',
          icon: Icons.people_outline,
          accent: colors.secondary,
          onTap: openGuestList,
        ),
        Feature(
          title: 'مين وصل؟',
          subtitle: 'Attendance',
          icon: Icons.how_to_reg_outlined,
          accent: AppColors.selectedTable,
          onTap: openAttendance,
        ),
      ],
    );
    final otherGroups = Column(
      children: [
        Category(
          number: '02',
          title: 'التجهيزات',
          cards: [
            Feature(
              title: 'هندسة القاعة',
              subtitle: 'Hall Designer',
              icon: Icons.grid_view_rounded,
              accent: AppColors.selectedTable,
              onTap: () => comingSoon(context),
            ),
            Feature(
              title: 'دعوات بلا زعل',
              subtitle: 'Invitations',
              icon: Icons.mail_outline,
              onTap: () => comingSoon(context),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Category(
          number: '03',
          title: 'التخطيط',
          cards: [
            Feature(
              title: 'حسابات العرس',
              subtitle: 'Wedding Budget',
              icon: Icons.account_balance_wallet_outlined,
              accent: colors.secondary,
              onTap: () => comingSoon(context),
            ),
            Feature(
              title: 'شو بعد ناقصنا؟',
              subtitle: 'Checklist',
              icon: Icons.checklist_rounded,
              accent: AppColors.selectedTable,
              onTap: () => comingSoon(context),
            ),
          ],
        ),
      ],
    );

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: guests),
          const SizedBox(width: 16),
          Expanded(flex: 4, child: otherGroups),
        ],
      );
    }

    return Column(children: [guests, const SizedBox(height: 14), otherGroups]);
  }

  void comingSoon(BuildContext context) {
    AppToast.info(context, 'بعدنا عم نحضّرلك هالقسم!');
  }

  @override
  Widget build(BuildContext context) {
    return ThemeSwitchingArea(
      child: Scaffold(
        key: scaffoldKey,
        appBar: MyAppBar(text: 'عرس بلا زعل', actions: const [ThemeSwitch()]),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 700;
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(wide ? 20 : 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DashboardHero(
                            wedding: wedding,
                            mascot: widget.mascot,
                          ),
                          const SizedBox(height: 14),
                          featureGroups(context, wide: wide),
                        ],
                      ),
                    );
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
