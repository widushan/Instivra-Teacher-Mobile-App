import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'teacher_home_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;

  const LoginScreen({super.key, required this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final user = await widget.authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => TeacherHomeScreen(
            authService: widget.authService,
            user: user,
          ),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'Invalid credentials. Please check your email and password.',
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.loginCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Soft emerald-mint gradient backdrop matching Instivra Web Login
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.loginGradientStart,
                  Colors.white,
                  AppColors.loginGradientEnd,
                ],
              ),
            ),
          ),

          // Decorative ambient emerald glows & concentric rings (matching Image 4)
          const CustomPaint(
            painter: _LoginBackdropPainter(),
            child: SizedBox.expand(),
          ),

          // Foreground content
          SafeArea(
            child: Column(
              children: [
                // Subtle top back button when navigated from LandingScreen
                if (canPop)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Back',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.85),
                          foregroundColor: AppColors.darkForest,
                          side: BorderSide(
                            color: AppColors.brand200.withValues(alpha: 0.7),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      ),
                    ),
                  ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 20,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Outer Gradient Border Ring + Crisp White Login Card
                            Container(
                              padding: const EdgeInsets.all(1.5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.brand300.withValues(alpha: 0.85),
                                    Colors.white,
                                    AppColors.brand500.withValues(alpha: 0.50),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.darkForest
                                        .withValues(alpha: 0.09),
                                    blurRadius: 34,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  28,
                                  24,
                                  28,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.96),
                                  borderRadius: BorderRadius.circular(26.5),
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Full unclipped Instivra Logo
                                      Center(
                                        child: Image.asset(
                                          'assets/images/instivra-logo.png',
                                          height: 76,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Serif Heading ("Welcome")
                                      Text(
                                        'Welcome',
                                        textAlign: TextAlign.center,
                                        style: AppTheme.serifHeading(
                                          fontSize: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Sign in to your Instivra teacher workspace.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          color: AppColors.darkMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 24),

                                      // Error Banner
                                      if (_errorMessage != null) ...[
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.errorBg,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.errorBorder,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.error_outline_rounded,
                                                color: AppColors.errorText,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  _errorMessage!,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    color: AppColors.errorText,
                                                    height: 1.35,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                      ],

                                      // Email Field
                                      const Text(
                                        'Email address',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkForest,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.darkForest,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: 'you@instivra.com',
                                          prefixIcon: Icon(
                                            Icons.mail_outline_rounded,
                                            size: 19,
                                            color: AppColors.inputIcon,
                                          ),
                                        ),
                                        validator: (val) {
                                          final v = (val ?? '').trim();
                                          if (v.isEmpty) {
                                            return 'Please enter your email address.';
                                          }
                                          if (!v.contains('@') ||
                                              !v.contains('.')) {
                                            return 'Enter a valid email address.';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 18),

                                      // Password Field with Eye Toggle
                                      const Text(
                                        'Password',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.darkForest,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.done,
                                        autofillHints: const [
                                          AutofillHints.password,
                                        ],
                                        onFieldSubmitted: (_) =>
                                            _handleSignIn(),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.darkForest,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: '••••••••••••',
                                          prefixIcon: const Icon(
                                            Icons.lock_outline_rounded,
                                            size: 19,
                                            color: AppColors.inputIcon,
                                          ),
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                              size: 19,
                                              color: AppColors.inputIcon,
                                            ),
                                          ),
                                        ),
                                        validator: (val) {
                                          if ((val ?? '').isEmpty) {
                                            return 'Please enter your password.';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),

                                      // Emerald Gradient Sign-In Button
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.brand500,
                                              AppColors.brand600,
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.brand500
                                                  .withValues(alpha: 0.30),
                                              blurRadius: 16,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton(
                                          onPressed: _submitting
                                              ? null
                                              : _handleSignIn,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            disabledBackgroundColor:
                                                Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            foregroundColor: Colors.white,
                                            minimumSize:
                                                const Size.fromHeight(52),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: _submitting
                                              ? const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 18,
                                                      height: 18,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                                Color>(
                                                          Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 10),
                                                    Text(
                                                      'Signing in...',
                                                      style: TextStyle(
                                                        fontSize: 14.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        'Sign In to Workspace',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 14.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 8),
                                                    Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
                                                      size: 18,
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Security Footer Note (matching Image 4)
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 15,
                                  color: AppColors.brand500,
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Access is limited to teacher accounts created by your institute.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.darkMuted,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the subtle concentric emerald rings & soft corner glows seen in the
/// Instivra Web Login background.
class _LoginBackdropPainter extends CustomPainter {
  const _LoginBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Subtle soft radial glows
    final topGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.brand300.withValues(alpha: 0.28),
          AppColors.brand300.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.92, size.height * 0.06),
          radius: size.width * 0.65,
        ),
      );
    canvas.drawRect(Offset.zero & size, topGlow);

    final bottomGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.brand200.withValues(alpha: 0.42),
          AppColors.brand200.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.08, size.height * 0.94),
          radius: size.width * 0.65,
        ),
      );
    canvas.drawRect(Offset.zero & size, bottomGlow);

    // Subtle concentric rings centered behind the login card
    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = AppColors.brand200.withValues(alpha: 0.55);

    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = AppColors.brand200.withValues(alpha: 0.30);

    final baseRadius = size.shortestSide * 0.58;
    canvas.drawCircle(center, baseRadius, innerRing);
    canvas.drawCircle(center, baseRadius * 1.32, outerRing);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
