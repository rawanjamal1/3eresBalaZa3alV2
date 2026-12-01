import 'package:flutter/material.dart';
import 'setup.dart';
import 'models/wedding.dart';
import 'seating.dart';
import 'guest_list.dart';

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

  Widget featureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF123B45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFF526B74)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: const Color(0xFFD8B982)),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'ElMessiri',
                  fontSize: 17,
                  color: Color(0xFFF6F0E7),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFFD8B982)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget categorySection({
    required String number,
    required String title,
    required List<Widget> cards,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'ElMessiri',
                fontSize: 23,
                color: Color(0xFFD8B982),
              ),
            ),
            const SizedBox(width: 15),
            const Expanded(child: Divider(color: Color(0xFF526B74))),
            const SizedBox(width: 15),
            Text(number, style: const TextStyle(color: Color(0xFFD8B982))),
          ],
        ),

        const SizedBox(height: 12),

        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 550
                ? cards.length
                : constraints.maxWidth >= 280
                ? 2
                : 1;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio:
                  ((constraints.maxWidth - (columns - 1) * 10) / columns) / 145,
              children: cards,
            );
          },
        ),

        const SizedBox(height: 16),
      ],
    );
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
      backgroundColor: const Color(0xFF0D202B),
      appBar: AppBar(
        title: const Text('عرس بلا زعل'),
        backgroundColor: const Color(0xFF123B45),
        foregroundColor: const Color(0xFFD8B982),
      ),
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
                      color: Color(0xFFF6F0E7),
                    ),
                  ),
                  const Text(
                    'كل التفاصيل بإيدك... والزعل ممنوع',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'ElMessiri',
                      fontSize: 20,
                      color: Color(0xFFD8B982),
                    ),
                  ),
                  const SizedBox(height: 25),

                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      children: [
                        categorySection(
                          number: '01',
                          title: 'المعازيم',
                          cards: [
                            featureCard(
                              title: 'هندسة المعازيم',
                              subtitle: 'Seating Planner',
                              icon: Icons.event_seat_outlined,
                              onTap: openSeating,
                            ),

                            featureCard(
                              title: 'لائحة المعازيم',
                              subtitle: 'Guest Management',
                              icon: Icons.people_outline,
                              onTap: openGuestList,
                            ),

                            featureCard(
                              title: 'مين وصل؟',
                              subtitle: 'Attendance',
                              icon: Icons.how_to_reg_outlined,
                              onTap: () => comingSoon(context),
                            ),
                          ],
                        ),

                        categorySection(
                          number: '02',
                          title: 'التجهيزات',
                          cards: [
                            featureCard(
                              title: 'هندسة القاعة',
                              subtitle: 'Hall Designer',
                              icon: Icons.grid_view_rounded,
                              onTap: () => comingSoon(context),
                            ),

                            featureCard(
                              title: 'دعوات بلا زعل',
                              subtitle: 'Invitations',
                              icon: Icons.mail_outline,
                              onTap: () => comingSoon(context),
                            ),
                          ],
                        ),

                        categorySection(
                          number: '03',
                          title: 'التخطيط',
                          cards: [
                            featureCard(
                              title: 'حسابات العرس',
                              subtitle: 'Wedding Budget',
                              icon: Icons.account_balance_wallet_outlined,
                              onTap: () => comingSoon(context),
                            ),

                            featureCard(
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
