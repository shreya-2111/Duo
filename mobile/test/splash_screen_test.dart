import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/features/navigation/screens/main_navigation_screen.dart';
import 'package:duo/features/onboarding/screens/onboarding_screen.dart';
import 'package:duo/features/splash/screens/splash_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SplashScreen renders original Duo logo, title, and tagline on #F5F3EB',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SplashScreen(authChecker: () async => false),
      ),
    );

    // Pump partway through animation so logo & title are visible
    await tester.pump(const Duration(milliseconds: 900));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFF5F3EB));

    expect(find.bySemanticsLabel('Duo Logo'), findsOneWidget);
    expect(find.text('Duo'), findsOneWidget);
    expect(find.text('Money Managed. Tasks Shared.'), findsOneWidget);

    // Complete animation and transition so no pending timers remain
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('SplashScreen navigates authenticated users directly to Dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SplashScreen(authChecker: () async => true),
      ),
    );

    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('SplashScreen navigates logged-out users to Onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SplashScreen(authChecker: () async => false),
      ),
    );

    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(MainNavigationScreen), findsNothing);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('SplashScreen renders cleanly across small, standard, and tablet Android sizes',
      (WidgetTester tester) async {
    const sizes = <Size>[
      Size(320, 568),  // Compact phone
      Size(390, 844),  // Standard phone
      Size(800, 1280), // Tablet
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final gate = Completer<bool>();
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(size),
          theme: AppTheme.lightTheme,
          home: SplashScreen(authChecker: () => gate.future),
        ),
      );

      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Duo'), findsOneWidget);
      expect(find.text('Money Managed. Tasks Shared.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Unmount SplashScreen before completing gate so we only test SplashScreen layout
      await tester.pumpWidget(const SizedBox.shrink());
      gate.complete(false);
      await tester.pumpAndSettle();
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
