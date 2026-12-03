import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/download_app_dialog.dart';
import '../providers/auth_provider.dart';
import 'admin/admin_dashboard_screen.dart';
import 'website/dating_website_screen.dart';

/// Main entrypoint screen that hosts the responsive HeartLink Dating Website
/// or [AdminDashboardScreen] when signed in as an administrator.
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
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    if (isAdmin) {
      return const AdminDashboardScreen();
    }
    return const DatingWebsiteScreen();
  }
}
