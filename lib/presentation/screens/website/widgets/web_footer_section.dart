import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';

class WebFooterSection extends StatelessWidget {
  final bool isDark;

  const WebFooterSection({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF09040E) : const Color(0xFFF1F5F9),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/HeartLink Glossy Heart Logo.png',

                    height: 80,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'SAFE • VERIFIED • RESPECTFUL DATING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: AppConstants.primaryPink,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '© 2026 HeartLink by Shivam Innovations. All rights reserved. '
                'Face biometric verification and screenshot protection patented technology.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
