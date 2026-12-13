import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'models/teacher_user.dart';
import 'screens/landing_screen.dart';
import 'screens/teacher_home_screen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const InstivraTeacherApp());
}

class InstivraTeacherApp extends StatelessWidget {
  final AuthService? authService;

  const InstivraTeacherApp({super.key, this.authService});

  @override
  Widget build(BuildContext context) {
    final service = authService ?? AuthService();

    return MaterialApp(
      title: 'Instivra - Teacher',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _AppEntryGate(authService: service),
    );
  }
}

/// Checks for an existing Sanctum Teacher session on startup.
/// Routes directly to TeacherHomeScreen if already signed in, otherwise LandingScreen.
class _AppEntryGate extends StatefulWidget {
  final AuthService authService;

  const _AppEntryGate({required this.authService});

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<_AppEntryGate> {
  bool _checking = true;
  TeacherUser? _user;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final user = await widget.authService.restoreSession();
    if (!mounted) return;
    setState(() {
      _user = user;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return Scaffold(
        backgroundColor: AppColors.loginCanvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/instivra-logo.png',
                height: 68,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 18),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.brand500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_user != null) {
      return TeacherHomeScreen(
        authService: widget.authService,
        user: _user!,
      );
    }

    return LandingScreen(authService: widget.authService);
  }
}
