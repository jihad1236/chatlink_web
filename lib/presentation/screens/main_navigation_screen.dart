import 'package:flutter/material.dart';
import '../../core/widgets/download_app_dialog.dart';
import 'website/dating_website_screen.dart';

/// Main entrypoint screen that hosts the responsive HeartLink Dating Website
/// delivering a consistent, fully responsive experience across mobile, tablet, and desktop viewports.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DownloadAppDialog.triggerLaunchPopupIfGuest(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const DatingWebsiteScreen();
  }
}
