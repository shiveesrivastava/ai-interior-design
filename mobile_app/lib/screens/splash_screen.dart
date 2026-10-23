import 'package:flutter/material.dart';
import '../widgets/app_ui.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RoomAiBackground(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            builder: (context, value, child) => Opacity(opacity: value, child: Transform.scale(scale: .94 + value * .06, child: child)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 78, height: 78, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(27)), child: Icon(Icons.auto_awesome_rounded, size: 39, color: Theme.of(context).colorScheme.onPrimary)),
              const SizedBox(height: 22),
              const Text('ROOMAI', style: TextStyle(fontSize: 30, letterSpacing: 5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('shape the feeling of home', style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}