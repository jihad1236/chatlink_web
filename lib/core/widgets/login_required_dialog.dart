import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../constants/app_constants.dart';

/// Convenient helper function to check whether user is logged in.
/// If user is a Guest, it displays [LoginRequiredDialog] and returns false.
/// If user is authenticated, it returns true and allows the action to proceed.
bool checkAuthOrPromptLogin(
  BuildContext context, {
  String action = 'perform this action',
}) {
  final auth = context.read<AuthProvider>();
  if (auth.isGuest) {
    LoginRequiredDialog.show(context, action: action);
    return false;
  }
  return true;
}

class LoginRequiredDialog extends StatelessWidget {
  final String action;

  const LoginRequiredDialog({
    super.key,
    required this.action,
  });

  static Future<void> show(
    BuildContext context, {
    String action = 'perform this action',
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => LoginRequiredDialog(action: action),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B0E2B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppConstants.primaryPink,
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryPink.withValues(alpha: 0.35),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with Close 'X'
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              // Lock / Heart Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppConstants.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryPink.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_person_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'Sign In Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle describing required action
              Text(
                'You are currently browsing as a Guest. You can explore verified singles freely, but you must sign in or join to $action.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : AppConstants.textDarkSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),

              // Credentials Quick Hint
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF28133C) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? const Color(0xFF4C206A) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: AppConstants.primaryPink),
                        const SizedBox(width: 6),
                        Text(
                          'Available Demo Credentials:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• User: test123@gmail.com  (Password: Password123@)\n• Admin: admin@gmail.com  (Password: Admin123@)',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : AppConstants.textDarkSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Sign In Button
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  icon: const Icon(Icons.login_rounded, color: Colors.white, size: 18),
                  label: const Text(
                    'Sign In Now',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Create Account Button
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
                icon: const Icon(Icons.person_add_rounded, size: 16, color: AppConstants.primaryPink),
                label: const Text(
                  'Create Free Account',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppConstants.primaryPink),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                  side: const BorderSide(color: AppConstants.primaryPink, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 6),

              // Dismiss / Continue Guest
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Continue Browsing as Guest',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 12,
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
