import 'package:flutter/material.dart';
import 'setup.dart';
import 'models/wedding.dart';
import 'seating.dart';
import 'guest_list.dart';

import 'theme/colors.dart';
import 'components/app_bar.dart';
import 'components/feature.dart';
import 'components/category.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Wedding? wedding;

  Future<void> openSeating() async {
    if (wedding == null) {
      final result = await Navigator.push<Wedding>(
        context,
        PageRouteBuilder<Wedding>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) {
            return const Setup();
          },
        ),
      );

      if (!mounted || result == null) return;

      setState(() {
        wedding = result;
      });
    }

    openPage(context, Seating(wedding: wedding!));
  }

  void openGuestList() {
    if (wedding == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('بلّشي بهندسة المعازيم أول شي!')),
      );

      return;
    }

    openPage(context, GuestList(wedding: wedding!));
  }

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) {
          return page;
        },
      ),
    );
  }

  void comingSoon(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('بعدنا عم نحضّرلك هالقسم!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MyAppBar(text: 'عرس بلا زعل'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'العرس عَ ذوقك!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Rakkas',
                      fontSize: 44,
                      color: AppColors.ivory,
                    ),
                  ),
                  const Text(
                    'كل التفاصيل بإيدك... والزعل ممنوع',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 20,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 25),

                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      children: [
                        Category(
                          number: '01',
                          title: 'المعازيم',
                          cards: [
                            Feature(
                              title: 'هندسة المعازيم',
                              subtitle: 'Seating Planner',
                              icon: Icons.event_seat_outlined,
                              onTap: openSeating,
                            ),

                            Feature(
                              title: 'لائحة المعازيم',
                              subtitle: 'Guest Management',
                              icon: Icons.people_outline,
                              onTap: openGuestList,
                            ),

                            Feature(
                              title: 'مين وصل؟',
                              subtitle: 'Attendance',
                              icon: Icons.how_to_reg_outlined,
                              onTap: () => comingSoon(context),
                            ),
                          ],
                        ),

                        Category(
                          number: '02',
                          title: 'التجهيزات',
                          cards: [
                            Feature(
                              title: 'هندسة القاعة',
                              subtitle: 'Hall Designer',
                              icon: Icons.grid_view_rounded,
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

                        Category(
                          number: '03',
                          title: 'التخطيط',
                          cards: [
                            Feature(
                              title: 'حسابات العرس',
                              subtitle: 'Wedding Budget',
                              icon: Icons.account_balance_wallet_outlined,
                              onTap: () => comingSoon(context),
                            ),

                            Feature(
                              title: 'شو بعد ناقصنا؟',
                              subtitle: 'Checklist',
                              icon: Icons.checklist_rounded,
                              onTap: () => comingSoon(context),
                            ),
                          ],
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
    );
  }
}
