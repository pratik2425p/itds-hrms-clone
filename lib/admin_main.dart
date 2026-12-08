import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clone_app/services/admin_auth_service.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/screens/admin/auth/admin_login_screen.dart';
import 'package:clone_app/screens/admin/dashboard/admin_main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdminAuthService().init();
  runApp(const LogiLeadAdminApp());
}

class LogiLeadAdminApp extends StatefulWidget {
  const LogiLeadAdminApp({super.key});

  @override
  State<LogiLeadAdminApp> createState() => _LogiLeadAdminAppState();
}

class _LogiLeadAdminAppState extends State<LogiLeadAdminApp> {
  final _adminAuthService = AdminAuthService();

  @override
  void initState() {
    super.initState();
    _adminAuthService.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _adminAuthService.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITDhrms - HR Operations & Administrative Command Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AdminColors.scaffoldBg,
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AdminColors.primaryBlue,
          primary: AdminColors.primaryBlue,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: _adminAuthService.isLoggedIn
          ? const AdminMainScreen()
          : const AdminLoginScreen(),
    );
  }
}
