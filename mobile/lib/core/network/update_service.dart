import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/api_constants.dart';
import '../theme/app_theme.dart';
import 'api_service.dart';

class AppUpdateInfo {
  final String latestVersion;
  final int latestBuild;
  final String downloadUrl;
  final String releaseNotes;
  final bool forceUpdate;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuild,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.forceUpdate,
  });

  bool get isUpdateAvailable => latestBuild > ApiConstants.currentBuild;
}

class UpdateService {
  static bool _checkedThisSession = false;

  static Future<AppUpdateInfo?> fetchLatestVersion() async {
    try {
      final res = await ApiService.get(
        ApiConstants.appVersion,
        withAuth: false,
        retry: false,
        redirectOnUnauthorized: false,
      );
      if (res.success && res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        return AppUpdateInfo(
          latestVersion: data['latest_version']?.toString() ?? ApiConstants.currentVersion,
          latestBuild: int.tryParse(data['latest_build']?.toString() ?? '') ?? ApiConstants.currentBuild,
          downloadUrl: data['download_url']?.toString() ?? '',
          releaseNotes: data['release_notes']?.toString() ?? '',
          forceUpdate: data['force_update'] == true,
        );
      }
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
    return null;
  }

  static Future<void> checkForUpdate(
    BuildContext context, {
    bool forceCheck = false,
    bool showUpToDateMessage = false,
  }) async {
    if (!forceCheck && _checkedThisSession) return;
    _checkedThisSession = true;

    final info = await fetchLatestVersion();
    if (!context.mounted) return;

    if (info == null) {
      if (showUpToDateMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not check for updates right now.')),
        );
      }
      return;
    }

    if (!info.isUpdateAvailable || info.downloadUrl.isEmpty) {
      if (showUpToDateMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You are on the latest version (v${ApiConstants.currentVersion}).'),
          ),
        );
      }
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: !info.forceUpdate,
      builder: (ctx) => PopScope(
        canPop: !info.forceUpdate,
        child: AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.system_update_rounded, color: DuoColors.primary, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Update Available (v${info.latestVersion})',
                  style: DuoTypography.cardHeading,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A newer version of Duo is ready to install.',
                style: DuoTypography.body.copyWith(color: DuoColors.textSecondary),
              ),
              if (info.releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DuoColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DuoColors.border),
                  ),
                  child: Text(
                    info.releaseNotes,
                    style: DuoTypography.secondaryLabel.copyWith(
                      color: DuoColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (!info.forceUpdate)
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Later'),
              ),
            ElevatedButton.icon(
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download APK'),
              onPressed: () async {
                final uri = Uri.tryParse(info.downloadUrl);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
                if (ctx.mounted && !info.forceUpdate) {
                  Navigator.of(ctx).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
