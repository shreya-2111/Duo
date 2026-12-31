import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/features/profile/screens/profile_screen.dart';
import 'package:duo/features/profile/widgets/settings_section.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.instance.loadTheme();
  });

  test('ThemeController defaults to Light and persists Dark across restarts', () async {
    expect(ThemeController.instance.themeMode, ThemeMode.light);
    expect(ThemeController.instance.appearanceLabel, 'Light');

    await ThemeController.instance.setThemeMode(ThemeMode.dark);
    expect(ThemeController.instance.themeMode, ThemeMode.dark);
    expect(ThemeController.instance.appearanceLabel, 'Dark');

    // Simulate fresh startup reading from SharedPreferences
    await ThemeController.instance.setThemeMode(ThemeMode.light);
    SharedPreferences.setMockInitialValues({'duo_theme_mode': 'dark'});
    await ThemeController.instance.loadTheme();
    expect(ThemeController.instance.themeMode, ThemeMode.dark);
  });

  testWidgets('ProfileScreen Appearance toggle switches Light and Dark themes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: ThemeController.instance,
        builder: (context, _) {
          return MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeController.instance.themeMode,
            home: const ProfileScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial Light label on Profile -> App Preferences -> Appearance
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);

    // Find the Switch inside the Appearance row and toggle it
    final appearanceRow = find.ancestor(
      of: find.text('Appearance'),
      matching: find.byType(NotificationSettingTile),
    );
    final appearanceSwitch = find.descendant(
      of: appearanceRow,
      matching: find.byType(Switch),
    );
    await tester.ensureVisible(appearanceSwitch);
    await tester.tap(appearanceSwitch);
    await tester.pumpAndSettle();

    expect(ThemeController.instance.isDarkMode, isTrue);
    expect(find.text('Dark'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, DuoDarkColors.background);
  });
}
