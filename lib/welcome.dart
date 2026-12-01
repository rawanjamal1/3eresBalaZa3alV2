import 'package:flutter/material.dart';
import 'components/rings.dart';
import 'dashboard.dart';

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



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF123B45), Color(0xFF0D202B), Color(0xFF091820)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
  'عرس بلا زعل',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Rakkas',
                    fontSize: 60,
                    color: Color(0xFFF6F0E7),
                  ),
                ),
              
              const SizedBox(height: 15),
             
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'لأنّ الفرحة بتجمعنا... والطاولات بتفرّقنا!',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'ElMessiri',
                      fontWeight: FontWeight.w500,
                      fontSize: 24,
                      color: Color(0xFFD8B982),
                    ),
                  ),
                ),
                
              
              const SizedBox(height: 20),

              Rings(animation: controller),

              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () async {
                    if (opening) return;

                    opening = true;
                    await Navigator.push(
  context,
  PageRouteBuilder<void>(
 transitionDuration: Duration.zero,
reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, animation, secondaryAnimation) {
      return const Dashboard();
    },
    
  ),
);

                    opening = false;
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD8B982),
                    foregroundColor: const Color(0xFF0D202B),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 35,
                      vertical: 18,
                    ),
                  ),
                  child: const Text(
                    'يلا بلا مشاكل',
                    style: TextStyle(
                      fontFamily: 'Alexandria',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
             
            ],
          ),
        ),
      ),
    );
  }
}
