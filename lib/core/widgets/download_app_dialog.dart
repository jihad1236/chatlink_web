import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../presentation/providers/auth_provider.dart';
import '../constants/app_constants.dart';

class DownloadAppDialog extends StatelessWidget {
  const DownloadAppDialog({super.key});

  static bool _hasLaunchedPopup = false;

  static void resetForTesting() {
    _hasLaunchedPopup = false;
  }

  static void triggerLaunchPopupIfGuest(BuildContext context) {
    try {
      final auth = context.read<AuthProvider>();
      if (!auth.isGuest) return;
    } catch (_) {}
    if (_hasLaunchedPopup) return;
    _hasLaunchedPopup = true;
    Future.delayed(const Duration(milliseconds: 700), () {
      if (context.mounted) {
        show(context);
      }
    });
  }

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => const DownloadAppDialog(),
    );
  }

  static Future<bool> openPlayStoreLink([BuildContext? context]) async {
    final uri = Uri.parse(AppConstants.playStoreUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (!launched) {
        return await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: '_blank',
        );
      }
      return launched;
    } catch (_) {
      try {
        return await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: '_blank',
        );
      } catch (_) {
        return false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B0E2B) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppConstants.primaryPink, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryPink.withValues(alpha: 0.35),
              blurRadius: 36,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close 'X' in top right corner
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              // App Icon with glow
              Image.asset(
                'assets/images/HeartLink Glossy Heart Logo.png',

                height: 80,
              ),
              const SizedBox(height: 18),

              // Title
              Text(
                'Please Download Our App\n& Enjoy Everything Properly',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                  letterSpacing: -0.5,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),

              // Message
              Text(
                'Please download our official mobile app to enjoy all HeartLink features properly! '
                'Unlock instant push notifications, real-time screenshot alerts, facial biometric verification, and protected messaging.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? Colors.white70
                      : AppConstants.textDarkSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),

              // Google Play Metadata Pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF27153D)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.shop_two_rounded,
                      color: AppConstants.onlineGreen,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Version 3.4.6 • 1,000+ Downloads • Shivam Innovations',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Download on Google Play Button
              Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => openPlayStoreLink(context),
                  icon: const Icon(
                    Icons.shop_two_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text(
                    'Get It On Google Play',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Dismiss Button
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Continue Exploring as Guest',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 13,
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
