import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/theme/app_theme.dart';
import '../../navigation/screens/main_navigation_screen.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  /// Optional override used in widget tests to deterministically simulate
  /// authenticated vs. unauthenticated states without live network calls.
  final Future<bool> Function()? authChecker;

  const SplashScreen({super.key, this.authChecker});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoFadeAnimation;
  late final Animation<double> _logoScaleAnimation;
  late final Animation<double> _titleFadeAnimation;
  late final Animation<double> _taglineFadeAnimation;
  late final Animation<Offset> _taglineSlideAnimation;

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );

    _logoFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.48, curve: Curves.easeOut),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _titleFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.65, curve: Curves.easeOut),
    );

    _taglineFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.88, curve: Curves.easeOut),
    );

    _taglineSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _startSplashSequence();
  }

  Future<void> _startSplashSequence() async {
    final animationFuture = _controller.forward().orCancel.catchError((_) {});
    final authFuture = _resolveAuthenticationState();

    final results = await Future.wait<dynamic>([
      animationFuture,
      authFuture,
    ]);

    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    final bool isAuthenticated = results[1] as bool;
    final Widget destination = isAuthenticated
        ? const MainNavigationScreen()
        : const OnboardingScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Future<bool> _resolveAuthenticationState() async {
    if (widget.authChecker != null) {
      return await widget.authChecker!();
    }

    final hasToken = await AuthStorage.isLoggedIn();
    if (!hasToken) return false;

    // Verify access token or attempt automatic refresh without triggering
    // global redirect so SplashScreen performs a single clean transition.
    final res = await ApiService.get(
      ApiConstants.profile,
      retry: true,
      redirectOnUnauthorized: false,
    );

    if (res.success) {
      return true;
    }

    if (res.statusCode == 401) {
      await AuthStorage.clearAuth();
      return false;
    }

    // Offline / transient network issue: retain session for local SQLite cache.
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final double logoSize = (shortestSide * 0.26).clamp(84.0, 128.0);

    final p = context.duoColors;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _logoFadeAnimation,
                  child: ScaleTransition(
                    scale: _logoScaleAnimation,
                    child: Image.asset(
                      'assets/icons/DUO_icon-only.png',
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                      semanticLabel: 'Duo Logo',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: _titleFadeAnimation,
                  child: Text(
                    'Duo',
                    style: DuoTypography.financialDisplay.copyWith(
                      letterSpacing: -0.6,
                      height: 1.1,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SlideTransition(
                  position: _taglineSlideAnimation,
                  child: FadeTransition(
                    opacity: _taglineFadeAnimation,
                    child: Text(
                      'Money Managed. Tasks Shared.',
                      textAlign: TextAlign.center,
                      style: DuoTypography.body.copyWith(
                        color: p.textSecondary,
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
