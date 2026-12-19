import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: const Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(child: _SplashTitle()),
    ),
  );
}

class _SplashTitle extends StatefulWidget {
  const _SplashTitle();

  @override
  State<_SplashTitle> createState() => _SplashTitleState();
}

class _SplashTitleState extends State<_SplashTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..forward();
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = (constraints.maxWidth * 0.105).clamp(30.0, 44.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: FadeTransition(
            opacity: _opacity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Daily Task',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  height: 1.1,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
