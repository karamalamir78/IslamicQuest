import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  Timer? _navTimer;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
    _navTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const HomeScreen()));
    });
  }
  @override
  void dispose() { _navTimer?.cancel(); _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical,
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 116, height: 116, padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.cream, shape: BoxShape.circle, border: Border.all(color: AppColors.gold, width: 3)),
                        child: Image.asset(AppConstants.logoAssetPath, fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(Icons.auto_stories, size: 60, color: AppColors.deepGreen))),
                      const SizedBox(height: 18),
                      Text(context.l10n.appName, textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.white, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      const Text('جميع الحقوق محفوظة للمطور PointTech ©', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      const Text('صُنع بكل الحب', style: TextStyle(color: AppColors.white)),
                      const SizedBox(height: 14),
                      const Text('كن داعماً للتطبيق وصانع الخير\nلنستمر في تطوير التطبيق ونشر الخير', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, height: 1.5)),
                      const SizedBox(height: 18),
                      FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.deepGreen),
                        onPressed: () => launchUrl(Uri.parse('https://www.buymeacoffee.com/'), mode: LaunchMode.externalApplication),
                        icon: const Icon(Icons.coffee), label: const Text('اشتري لي قهوة')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}