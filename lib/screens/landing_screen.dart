import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  final AuthService authService;

  const LandingScreen({super.key, required this.authService});

  static final Uri _instivraWebsiteUri = Uri.parse('https://instivra.vercel.app/');

  Future<void> _openInstivraWebsite() async {
    await launchUrl(
      _instivraWebsiteUri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 340),
        pageBuilder: (_, _, _) => LoginScreen(authService: authService),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = constraints.maxHeight;
          final isCompact = screenHeight < 720;
          final heroHeight = (screenHeight * (isCompact ? 0.77 : 0.80))
              .clamp(420.0, screenHeight - 134.0);
          final curveDepth = isCompact ? 32.0 : 44.0;

          return Column(
            children: [
              // ── TOP HERO SECTION WITH CURVED BOTTOM EDGE ──
              SizedBox(
                height: heroHeight,
                width: double.infinity,
                child: ClipPath(
                  clipper: _BottomArchClipper(curveDepth: curveDepth),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Mint base fallback behind illustration
                      const ColoredBox(color: Color(0xFFD6EFE3)),

                      // 3D Teacher Desk Illustration Background
                      Image.asset(
                        'assets/images/landing-bg.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.0, 0.82),
                      ),

                      // Soft top mint veil so Logo, Headline & Description stay razor-sharp
                      // while preserving the 3D teacher & floating emerald charts below
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.0, 0.30, 0.48, 0.64],
                            colors: [
                              Color(0xF8E4F6EE),
                              Color(0xE8ECFAF3),
                              Color(0x99E4F6EE),
                              Color(0x00E4F6EE),
                            ],
                          ),
                        ),
                      ),

                      // Top Editorial Header: Clean Instivra Logo + Title + High-Contrast Description
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            22,
                            isCompact ? 6 : 12,
                            22,
                            0,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Clean transparent Instivra Logo (no background box, larger & clear)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Image.asset(
                                      'assets/images/instivra-logo.png',
                                      height: isCompact ? 62 : 74,
                                      fit: BoxFit.contain,
                                      alignment: Alignment.centerLeft,
                                    ),
                                  ),

                                  SizedBox(height: isCompact ? 6 : 10),

                                  // Bold 3-line Editorial Title
                                  RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        fontSize: isCompact ? 28 : 33,
                                        fontWeight: FontWeight.w800,
                                        height: 1.12,
                                        letterSpacing: -0.7,
                                        color: AppColors.darkForest,
                                      ),
                                      children: const [
                                        TextSpan(text: 'Your Classes,\n'),
                                        TextSpan(
                                          text: 'Organized\n',
                                          style: TextStyle(
                                            color: AppColors.brand600,
                                          ),
                                        ),
                                        TextSpan(text: 'in One Place'),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: isCompact ? 8 : 10),

                                  // High-contrast Teacher-focused description
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 310),
                                    child: Text(
                                      'Manage your classes, track enrolled students, and monitor monthly fee income in one place.',
                                      style: TextStyle(
                                        fontSize: isCompact ? 13.5 : 14.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.44,
                                        color: AppColors.darkCharcoal
                                            .withValues(alpha: 0.88),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── BOTTOM WHITE CURVED ACTION DOCK + POWERED BY INSTIVRA ──
              Expanded(
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () => _openLogin(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.darkForest,
                                  foregroundColor: Colors.white,
                                  elevation: 6,
                                  shadowColor: AppColors.darkForest
                                      .withValues(alpha: 0.28),
                                  shape: const StadiumBorder(),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Get Started',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20,
                                      color: AppColors.brand400,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Powered by Instivra (links to https://instivra.vercel.app/)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Powered by ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.darkMuted
                                        .withValues(alpha: 0.85),
                                  ),
                                ),
                                MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: _openInstivraWebsite,
                                    child: const Text(
                                      'Instivra',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brand600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.brand400,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Creates the smooth upward-curving white arch along the bottom border of the
/// landing hero illustration, matching the reference design.
class _BottomArchClipper extends CustomClipper<Path> {
  final double curveDepth;

  const _BottomArchClipper({required this.curveDepth});

  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height - (curveDepth * 2),
        size.width,
        size.height,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _BottomArchClipper oldClipper) {
    return oldClipper.curveDepth != curveDepth;
  }
}
