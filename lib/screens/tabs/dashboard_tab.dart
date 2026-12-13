import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/teacher_user.dart';
import '../../services/api_client.dart';
import '../../services/teacher_api_service.dart';
import '../../widgets/teacher_ui_components.dart';
import '../class_detail_screen.dart';

class DashboardTab extends StatefulWidget {
  final TeacherApiService teacherApi;
  final TeacherUser user;
  final VoidCallback onOpenClassesTab;
  final VoidCallback onOpenIncomeTab;
  final VoidCallback onUnauthorized;

  const DashboardTab({
    super.key,
    required this.teacherApi,
    required this.user,
    required this.onOpenClassesTab,
    required this.onOpenIncomeTab,
    required this.onUnauthorized,
  });

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  String _billingMonth = Formatters.currentBillingMonth();
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _data = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.teacherApi.getDashboard(
        billingMonth: _billingMonth,
        year: Formatters.yearFromMonth(_billingMonth),
      );
      if (!mounted) return;
      setState(() => _data = res);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        widget.onUnauthorized();
        return;
      }
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _changeMonth(String nextMonth) {
    setState(() => _billingMonth = nextMonth);
    _loadDashboard();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final summary = (_data['summary'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final classWise = (_data['class_wise'] as List<dynamic>?) ?? <dynamic>[];
    final monthlyBreakdown =
        (_data['monthly_breakdown'] as List<dynamic>?) ?? <dynamic>[];
    final instituteJson = _data['institute'] as Map<String, dynamic>?;
    final instituteName = instituteJson?['name']?.toString() ??
        widget.user.institute?.name ??
        'Instivra';
    final instituteLogo = instituteJson?['logo_url']?.toString() ??
        widget.user.institute?.logoUrl;

    final currency = (_data['currency'] ?? 'LKR').toString();
    final reportYear =
        Formatters.toInt(_data['year']) > 0
            ? Formatters.toInt(_data['year'])
            : Formatters.yearFromMonth(_billingMonth);

    final totalClasses = Formatters.toInt(summary['class_count']);
    final totalStudents = Formatters.toInt(summary['student_count']);
    final totalEnrollments = Formatters.toInt(summary['total_enrollments']);
    final fullCards = Formatters.toInt(summary['full_card_count']);
    final halfCards = Formatters.toInt(summary['half_card_count']);
    final freeCards = Formatters.toInt(summary['free_card_count']);
    final paidCount = Formatters.toInt(summary['selected_month_paid_count']);
    final unpaidCount = Formatters.toInt(summary['selected_month_unpaid_count']);
    final prevMonth = (_data['previous_month'] ??
            Formatters.shiftMonth(_billingMonth, -1))
        .toString();

    final collectionRate = totalEnrollments > 0
        ? ((paidCount / totalEnrollments) * 100).round()
        : 0;

    double yearTotal = 0;
    for (final m in monthlyBreakdown) {
      if (m is Map<String, dynamic>) {
        yearTotal += Formatters.toDouble(m['income']);
      }
    }

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
        children: [
          // ── TOP GREETING & INSTITUTE ROW (inspired by Reference Image 2) ──
          Row(
            children: [
              InstituteLogoBadge(logoUrl: instituteLogo, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greetingText(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkMuted,
                      ),
                    ),
                    Text(
                      widget.user.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.serifHeading(fontSize: 21),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brand50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.brand200),
                ),
                child: Text(
                  instituteName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── MONTH SWITCHER ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MonthSwitcherPill(
                billingMonth: _billingMonth,
                onPrevious: () =>
                    _changeMonth(Formatters.shiftMonth(_billingMonth, -1)),
                onNext: () =>
                    _changeMonth(Formatters.shiftMonth(_billingMonth, 1)),
              ),
              TextButton.icon(
                onPressed: widget.onOpenIncomeTab,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brand700,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.bar_chart_rounded, size: 17),
                label: const Text(
                  'Reports',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null)
            ErrorRetryCard(message: _error!, onRetry: _loadDashboard)
          else ...[
            // ── COLLECTION PROGRESS & FULL INCOME HERO CARD ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.darkForest, AppColors.brand900],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkForest.withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CollectionProgressRing(
                    percentage: collectionRate,
                    size: 82,
                    strokeWidth: 8.5,
                    activeColor: AppColors.brand400,
                    trackColor: Colors.white.withValues(alpha: 0.16),
                    textColor: Colors.white,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FULL INCOME ($_billingMonth)',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppColors.brand300,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Formatters.formatMoney(
                              summary['selected_month_income'],
                              currency: currency,
                            ),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _darkChip(
                              '$paidCount Paid / $unpaidCount Unpaid',
                              AppColors.brand500.withValues(alpha: 0.25),
                              AppColors.brand200,
                            ),
                            _darkChip(
                              'Pending: ${Formatters.formatMoney(summary['selected_month_pending'], currency: currency)}',
                              Colors.white.withValues(alpha: 0.12),
                              Colors.white.withValues(alpha: 0.85),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── 2x2 SOFT TINTED KPI GRID (matching Reference Image 2 & Web) ──
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.32,
              children: [
                _KpiCard(
                  title: 'Classes Delivered',
                  value: '$totalClasses',
                  subtitle: '$totalEnrollments total enrollments',
                  icon: Icons.school_rounded,
                  iconBg: AppColors.surfaceMint,
                  iconColor: AppColors.brand600,
                ),
                _KpiCard(
                  title: 'My Students',
                  value: '$totalStudents',
                  subtitle: 'Full: $fullCards • Half: $halfCards • Free: $freeCards',
                  icon: Icons.groups_rounded,
                  iconBg: AppColors.surfaceBlue,
                  iconColor: const Color(0xFF2563EB),
                ),
                _KpiCard(
                  title: 'Past Month ($prevMonth)',
                  value: Formatters.formatMoney(
                    summary['previous_month_income'],
                    currency: currency,
                  ),
                  subtitle: 'Previous cycle income',
                  icon: Icons.history_rounded,
                  iconBg: AppColors.surfaceAmber,
                  iconColor: const Color(0xFFD97706),
                ),
                _KpiCard(
                  title: 'All-Time Income',
                  value: Formatters.formatMoney(
                    summary['all_time_income'],
                    currency: currency,
                  ),
                  subtitle: 'Cumulative earnings',
                  icon: Icons.trending_up_rounded,
                  iconBg: AppColors.surfaceLavender,
                  iconColor: const Color(0xFF7C3AED),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // ── CLASS-WISE STUDENTS (FULL / HALF / FREE) & INCOME ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Class-Wise Students & Income',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkForest,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onOpenClassesTab,
                  child: const Text(
                    'See All →',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (classWise.isEmpty)
              const EmptyStateCard(
                icon: Icons.school_outlined,
                title: 'No classes assigned yet',
                subtitle:
                    'Once your institute assigns classes to your account, they will appear here.',
              )
            else
              ...classWise.map((raw) {
                final cls = raw as Map<String, dynamic>;
                final clsId = Formatters.toInt(cls['class_id']);
                final clsName = (cls['class_name'] ?? 'Class').toString();
                final total = Formatters.toInt(cls['total_students']);
                final full = Formatters.toInt(cls['full_card_count']);
                final half = Formatters.toInt(cls['half_card_count']);
                final free = Formatters.toInt(cls['free_card_count']);
                final paid = Formatters.toInt(cls['paid_count']);
                final unpaid = Formatters.toInt(cls['unpaid_count']);
                final rate = Formatters.toInt(cls['collection_rate']);
                final clsCurrency = (cls['currency'] ?? currency).toString();

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ClassDetailScreen(
                          teacherApi: widget.teacherApi,
                          classId: clsId,
                          className: clsName,
                          initialBillingMonth: _billingMonth,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.inputBorder.withValues(alpha: 0.75),
                      ),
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
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    clsName,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkForest,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$paid Paid / $unpaid Unpaid ($rate%)',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brand50,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'Roster →',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brand700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (rate / 100.0).clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: AppColors.brand100,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.brand500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Card breakdown + Monthly Income
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _countBadge('Total $total', AppColors.canvas,
                                    AppColors.darkForest),
                                _countBadge('Full $full', AppColors.brand50,
                                    AppColors.brand700),
                                _countBadge('Half $half', AppColors.surfaceAmber,
                                    const Color(0xFFB45309)),
                                _countBadge('Free $free', AppColors.surfaceBlue,
                                    const Color(0xFF1D4ED8)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$_billingMonth Income',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                                  Text(
                                    Formatters.formatMoney(
                                      cls['selected_month_income'],
                                      currency: clsCurrency,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brand700,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$prevMonth Income',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                                  Text(
                                    Formatters.formatMoney(
                                      cls['previous_month_income'],
                                      currency: clsCurrency,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 14),

            // ── MONTHLY-WISE FULL INCOME BAR CHART (matches Web Teacher Dashboard) ──
            if (monthlyBreakdown.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.inputBorder.withValues(alpha: 0.75),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkForest.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monthly Full Income ($reportYear)',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkForest,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Tap any month bar to switch month',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.darkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brand50,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.brand200),
                          ),
                          child: Text(
                            Formatters.formatMoney(
                              yearTotal,
                              currency: currency,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brand700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MonthlyIncomeBarChart(
                      monthlyBreakdown: monthlyBreakdown,
                      selectedMonth: _billingMonth,
                      onMonthSelected: _changeMonth,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _darkChip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _countBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkMuted,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkForest,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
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
