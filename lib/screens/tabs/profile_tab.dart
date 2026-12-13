import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/teacher_user.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/teacher_api_service.dart';
import '../../widgets/teacher_ui_components.dart';

/// Teacher Profile tab styled after Reference Image 2's sleek Dark Profile Card,
/// adapted to Instivra's Dark Forest & Emerald palette.
class ProfileTab extends StatefulWidget {
  final AuthService authService;
  final TeacherApiService teacherApi;
  final TeacherUser user;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.authService,
    required this.teacherApi,
    required this.user,
    required this.onLogout,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Map<String, dynamic> _summary = <String, dynamic>{};
  String? _subjectName;
  String _currency = 'LKR';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final data = await widget.teacherApi.getDashboard();
      if (!mounted) return;
      final teacher = data['teacher'] as Map<String, dynamic>?;
      final subject = teacher?['subject'] as Map<String, dynamic>?;
      setState(() {
        _summary = (data['summary'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
        _subjectName = subject?['name']?.toString();
        _currency = (data['currency'] ?? 'LKR').toString();
      });
    } catch (_) {
      // Keep profile accessible even if stats fail transiently
    }
  }

  Future<void> _openChangePasswordSheet() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    bool obscureCur = true;
    bool obscureNew = true;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                20,
                22,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.inputBorder,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Change Password',
                      style: AppTheme.serifHeading(fontSize: 22),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Update your Instivra teacher login password.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
                    ),
                    const SizedBox(height: 16),
                    if (error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.errorBorder),
                        ),
                        child: Text(
                          error!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.errorText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: currentCtrl,
                      obscureText: obscureCur,
                      decoration: InputDecoration(
                        labelText: 'Current Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setSheetState(() => obscureCur = !obscureCur),
                          icon: Icon(
                            obscureCur
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 19,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Enter current password' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: newCtrl,
                      obscureText: obscureNew,
                      decoration: InputDecoration(
                        labelText: 'New Password (min 8 chars)',
                        prefixIcon: const Icon(Icons.vpn_key_outlined, size: 19),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setSheetState(() => obscureNew = !obscureNew),
                          icon: Icon(
                            obscureNew
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 19,
                          ),
                        ),
                      ),
                      validator: (v) => (v ?? '').length < 8
                          ? 'Password must be at least 8 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmCtrl,
                      obscureText: obscureNew,
                      decoration: const InputDecoration(
                        labelText: 'Confirm New Password',
                        prefixIcon: Icon(Icons.check_circle_outline, size: 19),
                      ),
                      validator: (v) => v != newCtrl.text
                          ? 'Passwords do not match'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: saving
                            ? null
                            : () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                setSheetState(() {
                                  saving = true;
                                  error = null;
                                });
                                try {
                                  await widget.authService.changePassword(
                                    currentPassword: currentCtrl.text,
                                    newPassword: newCtrl.text,
                                    confirmPassword: confirmCtrl.text,
                                  );
                                  if (!ctx.mounted) return;
                                  Navigator.of(ctx).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Password updated successfully.',
                                        ),
                                        backgroundColor: AppColors.brand600,
                                      ),
                                    );
                                  }
                                } on ApiException catch (e) {
                                  setSheetState(() {
                                    error = e.message;
                                    saving = false;
                                  });
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brand500,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Update Password',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final institute = widget.user.institute;
    final classCount = Formatters.toInt(_summary['class_count']);
    final studentCount = Formatters.toInt(_summary['student_count']);
    final allTime = Formatters.formatCompactNumber(_summary['all_time_income']);

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadStats,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
        children: [
          // ── DARK FOREST PROFILE HERO CARD (inspired by Image 2 Profile screen) ──
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkForest, AppColors.brand900],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkForest.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.brand500,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          Formatters.initials(widget.user.name),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.displayName,
                            style: AppTheme.serifHeading(
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brand500.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Verified Teacher',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brand200,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 3-Column Glass Stats Strip
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _heroStat('$classCount', 'Classes'),
                      _heroDivider(),
                      _heroStat('$studentCount', 'Students'),
                      _heroDivider(),
                      _heroStat('$_currency $allTime', 'All-Time'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── INSTITUTE WORKSPACE CARD ──
          if (institute != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.inputBorder.withValues(alpha: 0.8),
                ),
              ),
              child: Row(
                children: [
                  InstituteLogoBadge(logoUrl: institute.logoUrl, size: 46),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'INSTITUTE WORKSPACE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppColors.brand600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          institute.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkForest,
                          ),
                        ),
                        if (institute.category != null ||
                            institute.district != null)
                          Text(
                            [?institute.category, ?institute.district]
                                .join(' • '),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.darkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // ── ACCOUNT DETAILS ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.inputBorder.withValues(alpha: 0.8),
              ),
            ),
            child: Column(
              children: [
                _infoRow(
                  Icons.phone_outlined,
                  'Contact Number',
                  widget.user.contactNo ?? '—',
                ),
                const Divider(height: 20, color: AppColors.inputBorder),
                _infoRow(
                  Icons.badge_outlined,
                  'NIC Number',
                  widget.user.nicNo ?? '—',
                ),
                if (_subjectName != null) ...[
                  const Divider(height: 20, color: AppColors.inputBorder),
                  _infoRow(
                    Icons.menu_book_outlined,
                    'Primary Subject',
                    _subjectName!,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── SECURITY & ACTIONS ──
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.inputBorder.withValues(alpha: 0.8),
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: _openChangePasswordSheet,
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMint,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      color: AppColors.brand600,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Change Password',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkForest,
                    ),
                  ),
                  subtitle: const Text(
                    'Update your login credentials',
                    style: TextStyle(fontSize: 11.5, color: AppColors.darkMuted),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.inputIcon,
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  onTap: widget.onLogout,
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.errorText,
                      size: 20,
                    ),
                  ),
                  title: const Text(
                    'Sign Out',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.errorText,
                    ),
                  ),
                  subtitle: const Text(
                    'End current teacher session on this device',
                    style: TextStyle(fontSize: 11.5, color: AppColors.darkMuted),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Powered by Instivra link
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Powered by ',
                  style: TextStyle(fontSize: 12, color: AppColors.darkMuted),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => launchUrl(
                      Uri.parse('https://instivra.vercel.app/'),
                      mode: LaunchMode.externalApplication,
                      webOnlyWindowName: '_blank',
                    ),
                    child: const Text(
                      'Instivra',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand600,
                        decoration: TextDecoration.underline,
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

  Widget _heroStat(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.white.withValues(alpha: 0.68),
          ),
        ),
      ],
    );
  }

  Widget _heroDivider() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.16),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.brand600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkForest,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
