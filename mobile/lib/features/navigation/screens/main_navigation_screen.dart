import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/network/update_service.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/custom_bottom_navigation.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../money/screens/money_screen.dart';
import '../../tasks/screens/my_tasks_screen.dart';
import '../../profile/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        UpdateService.checkForUpdate(context);
      }
    });
  }

  void switchTab(int index) {
    if (mounted && index >= 0 && index < 4) {
      setState(() => _selectedIndex = index);
    }
  }

  Future<bool> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.exit_to_app_rounded, color: DuoColors.primary, size: 24),
            SizedBox(width: 10),
            Text(
              'Exit Duo?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: DuoColors.textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to exit the application?',
          style: TextStyle(color: DuoColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: DuoColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: DuoColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Exit', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateTab: switchTab),
      MoneyScreen(onBack: () => switchTab(0)),
      MyTasksScreen(onBack: () => switchTab(0)),
      ProfileScreen(onBack: () => switchTab(0)),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (_selectedIndex != 0) {
          // If on secondary tab, back gesture/button takes user to Home tab
          switchTab(0);
        } else {
          // If already on Home tab, confirm before closing the application
          final exit = await _showExitDialog();
          if (exit && mounted) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
        bottomNavigationBar: CustomBottomNavigation(
          currentIndex: _selectedIndex,
          onTap: switchTab,
        ),
      ),
    );
  }
}
