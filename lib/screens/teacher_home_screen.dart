import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/teacher_user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/teacher_api_service.dart';
import 'landing_screen.dart';

/// Connected Teacher Portal home screen powered by GET /api/v1/teacher/dashboard.
class TeacherHomeScreen extends StatefulWidget {
  final AuthService authService;
  final TeacherUser user;

  const TeacherHomeScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  late final TeacherApiService _teacherApi;
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _dashboard = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _teacherApi = TeacherApiService(widget.authService.api);
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _teacherApi.getDashboard();
      if (!mounted) return;
      setState(() => _dashboard = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _handleLogout();
        return;
      }
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleLogout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LandingScreen(authService: widget.authService),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = (_dashboard['stats'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final billingMonth = (_dashboard['billing_month'] ?? '').toString();
    final institute = widget.user.institute;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          children: [
            if (institute?.logoUrl != null && institute!.logoUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  institute.logoUrl!,
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => _fallbackInstituteIcon(),
                ),
              )
            else
              _fallbackInstituteIcon(),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    institute?.name ?? 'Instivra Teacher',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkForest,
                    ),
                  ),
                  const Text(
                    'Teacher Portal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brand600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _handleLogout,
            tooltip: 'Sign Out',
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.darkMuted,
              size: 21,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.brand500,
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Teacher Welcome Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.darkForest, AppColors.brand800],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkForest.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brand500.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      billingMonth.isNotEmpty
                          ? 'Active Month • $billingMonth'
                          : 'Instivra Teacher Workspace',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brand200,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome, ${widget.user.displayName}',
                    style: AppTheme.serifHeading(
                      fontSize: 23,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.email,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.brand500),
                ),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.errorBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.errorText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _loadDashboard,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  _StatCard(
                    label: 'My Classes',
                    value: '${stats['total_classes'] ?? 0}',
                    icon: Icons.school_rounded,
                    tint: AppColors.surfaceMint,
                    iconColor: AppColors.brand600,
                  ),
                  _StatCard(
                    label: 'My Students',
                    value: '${stats['total_students'] ?? 0}',
                    icon: Icons.groups_rounded,
                    tint: AppColors.surfaceBlue,
                    iconColor: const Color(0xFF2563EB),
                  ),
                  _StatCard(
                    label: 'Monthly Income',
                    value: 'LKR ${stats['monthly_collected'] ?? '0.00'}',
                    icon: Icons.account_balance_wallet_rounded,
                    tint: AppColors.surfaceAmber,
                    iconColor: const Color(0xFFD97706),
                  ),
                  _StatCard(
                    label: 'Paid / Unpaid',
                    value:
                        '${stats['monthly_paid_count'] ?? 0} / ${stats['monthly_unpaid_count'] ?? 0}',
                    icon: Icons.receipt_long_rounded,
                    tint: AppColors.surfaceLavender,
                    iconColor: const Color(0xFF7C3AED),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackInstituteIcon() {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.brand50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.brand100),
      ),
      child: const Icon(
        Icons.apartment_rounded,
        size: 18,
        color: AppColors.brand600,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkForest,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
