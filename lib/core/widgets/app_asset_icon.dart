import 'package:flutter/material.dart';

/// Centralized paths for custom PNG icons in `assets/icons/`.
class AppIcons {
  AppIcons._();

  static const String camera = 'assets/icons/camera.png';
  static const String chat = 'assets/icons/chat.png';
  static const String crown = 'assets/icons/crown.png';
  static const String female = 'assets/icons/female-gender-symbol.png';
  static const String moon = 'assets/icons/moon.png';
  static const String security = 'assets/icons/security.png';
  static const String telephoneCall = 'assets/icons/telephone-call.png';
  static const String verify = 'assets/icons/verify.png';
  static const String videoCalling = 'assets/icons/video-calling.png';
}

/// Renders a custom PNG icon from `assets/icons/` at the requested size.
class AppAssetIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final Color? color;

  const AppAssetIcon(
    this.assetPath, {
    super.key,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color,
    );
  }
}
