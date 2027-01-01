import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/update_service.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../budgets/screens/budget_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../widgets/app_version_footer.dart';
import '../widgets/profile_header.dart';
import '../widgets/settings_section.dart';
import '../widgets/user_profile_card.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const ProfileScreen({super.key, this.onBack});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _prefBudgetAlerts = 'duo_pref_budget_alerts';
  static const String _prefTaskReminders = 'duo_pref_task_reminders';

  Map<String, dynamic>? _user;
  bool _budgetAlertsEnabled = true;
  bool _taskRemindersEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadProfileAndPrefs();
  }

  Future<void> _loadProfileAndPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final localUser = await AuthStorage.getUserData();

    if (mounted) {
      setState(() {
        _user = localUser;
        _budgetAlertsEnabled = prefs.getBool(_prefBudgetAlerts) ?? true;
        _taskRemindersEnabled = prefs.getBool(_prefTaskReminders) ?? true;
      });
    }

    // Refresh profile silently from backend if online
    final res = await ApiService.get(
      ApiConstants.profile,
      retry: true,
      redirectOnUnauthorized: false,
    );
    if (res.success && res.data is Map && mounted) {
      final freshUser = Map<String, dynamic>.from(res.data as Map);
      final access = await AuthStorage.getAccessToken();
      final refresh = await AuthStorage.getRefreshToken();
      if (access != null && refresh != null) {
        await AuthStorage.saveAuthData(
          accessToken: access,
          refreshToken: refresh,
          user: freshUser,
        );
      }
      if (mounted) {
        setState(() => _user = freshUser);
      }
    }
  }

  Future<void> _setBudgetAlerts(bool val) async {
    setState(() => _budgetAlertsEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefBudgetAlerts, val);
  }

  Future<void> _setTaskReminders(bool val) async {
    setState(() => _taskRemindersEnabled = val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefTaskReminders, val);
  }

  Future<void> _showEditProfileDialog() async {
    final currentName = _user?['name']?.toString() ?? '';
    final controller = TextEditingController(text: currentName);
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Display Name',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: DuoColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Enter your name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final trimmed = controller.text.trim();
                      if (trimmed.isEmpty) return;

                      setDialogState(() => isSaving = true);
                      final res = await ApiService.patch(
                        ApiConstants.profile,
                        {'name': trimmed},
                      );

                      if (!ctx.mounted) return;
                      if (res.success && res.data is Map) {
                        final updatedUser = Map<String, dynamic>.from(
                          res.data as Map,
                        );
                        final access = await AuthStorage.getAccessToken();
                        final refresh = await AuthStorage.getRefreshToken();
                        if (access != null && refresh != null) {
                          await AuthStorage.saveAuthData(
                            accessToken: access,
                            refreshToken: refresh,
                            user: updatedUser,
                          );
                        }
                        if (mounted) {
                          setState(() => _user = updatedUser);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profile updated successfully.'),
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } else {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                res.errorMessage ?? 'Could not update profile.',
                              ),
                              backgroundColor: DuoColors.expenseRed,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog({
    required String title,
    required IconData icon,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: DuoColors.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(body),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of Duo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: DuoColors.expenseRed,
            ),
            onPressed: () async {
              final rootNav = Navigator.of(context);
              final dialogNav = Navigator.of(ctx);
              await AuthStorage.clearAuth();
              dialogNav.pop();
              rootNav.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String? _formatMemberSince() {
    final raw = _user?['date_joined']?.toString() ??
        _user?['created_at']?.toString();
    if (raw == null || raw.isEmpty) return null;
    final dt = DateTime.tryParse(raw);
    if (dt == null) return null;
    return DateFormat('MMM yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _user?['name']?.toString().trim().isNotEmpty == true
        ? _user!['name'].toString()
        : 'Duo User';
    final displayEmail = _user?['email']?.toString().trim().isNotEmpty == true
        ? _user!['email'].toString()
        : 'user@duo.app';

    return Scaffold(
      backgroundColor: context.duoColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A. Header
              ProfileHeader(onBack: widget.onBack),
              const SizedBox(height: 18),

              // B. User Profile Card
              UserProfileCard(
                name: displayName,
                email: displayEmail,
                memberSince: _formatMemberSince(),
                onEditProfile: _showEditProfileDialog,
              ),
              const SizedBox(height: 22),

              // C. Financial Settings
              SettingsSection(
                title: 'Financial Settings',
                children: [
                  SettingsTile(
                    icon: Icons.savings_outlined,
                    title: 'Monthly Budget & Alerts',
                    subtitle: 'Spending limit and alert thresholds',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BudgetScreen()),
                      );
                    },
                  ),
                  SettingsTile(
                    icon: Icons.insights_rounded,
                    title: 'Spending Analytics',
                    subtitle: 'Category breakdown and monthly trends',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InsightsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // D. Notifications
              SettingsSection(
                title: 'Notifications',
                children: [
                  NotificationSettingTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Budget Alerts',
                    subtitle: 'Warn when spending crosses thresholds',
                    value: _budgetAlertsEnabled,
                    onChanged: _setBudgetAlerts,
                  ),
                  NotificationSettingTile(
                    icon: Icons.alarm_on_rounded,
                    title: 'Task Due Reminders',
                    subtitle: 'Reminders for scheduled task deadlines',
                    value: _taskRemindersEnabled,
                    onChanged: _setTaskReminders,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // E. App Preferences
              SettingsSection(
                title: 'App Preferences',
                children: [
                  ListenableBuilder(
                    listenable: ThemeController.instance,
                    builder: (context, _) {
                      return NotificationSettingTile(
                        icon: ThemeController.instance.isDarkMode
                            ? Icons.nights_stay_rounded
                            : Icons.light_mode_outlined,
                        title: 'Appearance',
                        subtitle: ThemeController.instance.appearanceLabel,
                        value: ThemeController.instance.isDarkMode,
                        onChanged: (isDark) {
                          ThemeController.instance.setThemeMode(
                            isDark ? ThemeMode.dark : ThemeMode.light,
                          );
                        },
                      );
                    },
                  ),
                  SettingsTile(
                    icon: Icons.currency_rupee_rounded,
                    title: 'Currency',
                    trailingValue: 'INR (₹)',
                    onTap: () => _showInfoDialog(
                      title: 'Currency',
                      icon: Icons.currency_rupee_rounded,
                      body:
                          'All budgets, expenses, and analytics are formatted in Indian Rupees (₹ INR) using the en_IN locale.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // F. Privacy & Data
              SettingsSection(
                title: 'Privacy & Data',
                children: [
                  SettingsTile(
                    icon: Icons.shield_outlined,
                    iconColor: context.duoColors.income,
                    title: 'Privacy & Local Storage',
                    subtitle: 'How your personal data is stored and protected',
                    onTap: () => _showInfoDialog(
                      title: 'Privacy & Data',
                      icon: Icons.shield_outlined,
                      body:
                          'Private Account\n'
                          'Your expenses, budgets, and tasks are strictly private to your account and are never visible to other users.\n\n'
                          'Device Storage\n'
                          'Recent records are cached securely on your phone for fast offline access and automatically stay in sync when you are online.\n\n'
                          'Sign-Out Protection\n'
                          'Your active session is stored locally on this device and is immediately cleared whenever you sign out.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // G. About Duo
              SettingsSection(
                title: 'About Duo',
                children: [
                  SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About Duo',
                    trailingValue: 'v${ApiConstants.currentVersion}',
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Duo',
                        applicationVersion: ApiConstants.currentVersion,
                        applicationLegalese: 'Money Managed. Tasks Shared.',
                        applicationIcon: Image.asset(
                          'assets/icons/DUO_icon-only.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                        ),
                      );
                    },
                  ),
                  SettingsTile(
                    icon: Icons.system_update_rounded,
                    title: 'Check for Updates',
                    subtitle: 'Get the latest GitHub release',
                    onTap: () => UpdateService.checkForUpdate(
                      context,
                      forceCheck: true,
                      showUpToDateMessage: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Sign Out
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: DuoColors.expenseRed),
                    foregroundColor: DuoColors.expenseRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(
                    'Sign Out',
                    style: DuoTypography.button.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: DuoColors.expenseRed,
                    ),
                  ),
                  onPressed: _handleLogout,
                ),
              ),
              const SizedBox(height: 24),

              // Footer
              const AppVersionFooter(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
