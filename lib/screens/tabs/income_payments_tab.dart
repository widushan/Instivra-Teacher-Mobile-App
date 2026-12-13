import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/api_client.dart';
import '../../services/teacher_api_service.dart';
import '../../widgets/teacher_ui_components.dart';

/// Unified Analytics, Class-Wise Income & Fee Payment Receipts tab
/// (inspired by Reference Image 2's Analytics screen & Web Teacher Income/Payments).
class IncomePaymentsTab extends StatefulWidget {
  final TeacherApiService teacherApi;
  final VoidCallback onUnauthorized;

  const IncomePaymentsTab({
    super.key,
    required this.teacherApi,
    required this.onUnauthorized,
  });

  @override
  State<IncomePaymentsTab> createState() => _IncomePaymentsTabState();
}

class _IncomePaymentsTabState extends State<IncomePaymentsTab> {
  String _billingMonth = Formatters.currentBillingMonth();
  int _segment = 0; // 0 = Overview, 1 = Class-Wise, 2 = Receipts
  int? _receiptClassId;

  bool _loading = true;
  String? _error;
  Map<String, dynamic> _report = <String, dynamic>{};
  Map<String, dynamic> _paymentsData = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.teacherApi.getIncomeReport(
          billingMonth: _billingMonth,
          year: Formatters.yearFromMonth(_billingMonth),
        ),
        widget.teacherApi.getPayments(
          billingMonth: _billingMonth,
          schoolClassId: _receiptClassId,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _report = results[0];
        _paymentsData = results[1];
      });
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

  Future<void> _reloadReceiptsOnly() async {
    try {
      final res = await widget.teacherApi.getPayments(
        billingMonth: _billingMonth,
        schoolClassId: _receiptClassId,
      );
      if (!mounted) return;
      setState(() => _paymentsData = res);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  void _changeMonth(String nextMonth) {
    setState(() => _billingMonth = nextMonth);
    _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final summary = (_report['summary'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final classWise = (_report['class_wise'] as List<dynamic>?) ?? <dynamic>[];
    final monthlyBreakdown =
        (_report['monthly_breakdown'] as List<dynamic>?) ?? <dynamic>[];
    final currency = (_report['currency'] ?? 'LKR').toString();

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
        children: [
          Text(
            'Income & Payments',
            style: AppTheme.serifHeading(fontSize: 24),
          ),
          const SizedBox(height: 4),
          const Text(
            'Full monthly income, class-wise earnings, and fee receipts.',
            style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
          ),
          const SizedBox(height: 14),

          // Month Switcher
          Align(
            alignment: Alignment.centerLeft,
            child: MonthSwitcherPill(
              billingMonth: _billingMonth,
              onPrevious: () =>
                  _changeMonth(Formatters.shiftMonth(_billingMonth, -1)),
              onNext: () =>
                  _changeMonth(Formatters.shiftMonth(_billingMonth, 1)),
            ),
          ),
          const SizedBox(height: 14),

          // 3-Segment Pill Switcher (inspired by Image 2 Analytics screen)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Row(
              children: [
                _segmentButton('Overview', 0),
                _segmentButton('Class-Wise', 1),
                _segmentButton('Receipts', 2),
              ],
            ),
          ),

          const SizedBox(height: 18),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null)
            ErrorRetryCard(message: _error!, onRetry: _loadAll)
          else if (_segment == 0)
            _buildOverviewSection(summary, monthlyBreakdown, currency)
          else if (_segment == 1)
            _buildClassWiseSection(classWise, currency)
          else
            _buildReceiptsSection(classWise, currency),
        ],
      ),
    );
  }

  Widget _segmentButton(String label, int index) {
    final active = _segment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _segment = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.brand500 : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.brand500.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.darkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewSection(
    Map<String, dynamic> summary,
    List<dynamic> monthlyBreakdown,
    String currency,
  ) {
    final totalEnrollments = Formatters.toInt(summary['total_enrollments']);
    final paidCount = Formatters.toInt(summary['selected_month_paid_count']);
    final unpaidCount = Formatters.toInt(summary['selected_month_unpaid_count']);
    final fullCards = Formatters.toInt(summary['full_card_count']);
    final halfCards = Formatters.toInt(summary['half_card_count']);
    final freeCards = Formatters.toInt(summary['free_card_count']);
    final changePct = Formatters.toDouble(summary['income_change_percent']);
    final rate = totalEnrollments > 0
        ? ((paidCount / totalEnrollments) * 100).round()
        : 0;
    final reportYear = Formatters.yearFromMonth(_billingMonth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Analytics Score / Collection Card (Image 2 Analytics style)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.brand100),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkForest.withValues(alpha: 0.045),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              CollectionProgressRing(
                percentage: rate,
                size: 84,
                strokeWidth: 9,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: changePct >= 0
                                ? AppColors.brand50
                                : AppColors.errorBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${changePct >= 0 ? '↑ +' : '↓ '}${changePct.toStringAsFixed(1)}% vs last mo',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: changePct >= 0
                                  ? AppColors.brand700
                                  : AppColors.errorText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        Formatters.formatMoney(
                          summary['selected_month_income'],
                          currency: currency,
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkForest,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$paidCount Paid • $unpaidCount Unpaid • Pending ${Formatters.formatMoney(summary['selected_month_pending'], currency: currency)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.darkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3 Comparison Metric Cards
        Row(
          children: [
            Expanded(
              child: _smallMetric(
                'Past Month',
                Formatters.formatMoney(
                  summary['previous_month_income'],
                  currency: currency,
                ),
                AppColors.surfaceAmber,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _smallMetric(
                'All-Time Total',
                Formatters.formatMoney(
                  summary['all_time_income'],
                  currency: currency,
                ),
                AppColors.surfaceMint,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Card Distribution Strip (Full / Half / Free)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.inputBorder.withValues(alpha: 0.75),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Card Type Distribution',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkForest,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _cardCountTile(
                    'Full Card',
                    fullCards,
                    AppColors.brand50,
                    AppColors.brand700,
                  ),
                  const SizedBox(width: 8),
                  _cardCountTile(
                    'Half Card',
                    halfCards,
                    AppColors.surfaceAmber,
                    const Color(0xFFB45309),
                  ),
                  const SizedBox(width: 8),
                  _cardCountTile(
                    'Free Card',
                    freeCards,
                    AppColors.surfaceBlue,
                    const Color(0xFF1D4ED8),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Interactive 12-Month Full Income Chart
        if (monthlyBreakdown.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.inputBorder.withValues(alpha: 0.75),
              ),
            ),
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
                const SizedBox(height: 3),
                const Text(
                  'Tap any bar to switch the active month',
                  style: TextStyle(fontSize: 11, color: AppColors.darkMuted),
                ),
                const SizedBox(height: 16),
                MonthlyIncomeBarChart(
                  monthlyBreakdown: monthlyBreakdown,
                  selectedMonth: _billingMonth,
                  onMonthSelected: _changeMonth,
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.inputBorder),
                const SizedBox(height: 8),
                ...monthlyBreakdown.where((raw) {
                  final m = raw as Map<String, dynamic>;
                  return Formatters.toDouble(m['income']) > 0 ||
                      m['billing_month'] == _billingMonth;
                }).map((raw) {
                  final m = raw as Map<String, dynamic>;
                  final isSel = m['billing_month'] == _billingMonth;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSel
                                    ? AppColors.brand500
                                    : AppColors.brand200,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              (m['label'] ?? '').toString(),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight:
                                    isSel ? FontWeight.w800 : FontWeight.w600,
                                color: AppColors.darkForest,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${Formatters.toInt(m['paid_count'])} paid  •  ${Formatters.formatMoney(m['income'], currency: currency)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSel
                                ? AppColors.brand700
                                : AppColors.darkMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildClassWiseSection(List<dynamic> classWise, String currency) {
    if (classWise.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.bar_chart_rounded,
        title: 'No class-wise income data',
        subtitle: 'Class income breakdowns will appear once classes are active.',
      );
    }

    return Column(
      children: classWise.map((raw) {
        final cls = raw as Map<String, dynamic>;
        final clsCurrency = (cls['currency'] ?? currency).toString();
        final rate = Formatters.toInt(cls['collection_rate']);
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.inputBorder.withValues(alpha: 0.75),
            ),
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
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      (cls['class_name'] ?? 'Class').toString(),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkForest,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.brand50,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$rate% paid',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _miniChip(
                    'Total: ${Formatters.toInt(cls['total_students'])}',
                    AppColors.canvas,
                    AppColors.darkForest,
                  ),
                  _miniChip(
                    'Full: ${Formatters.toInt(cls['full_card_count'])}',
                    AppColors.brand50,
                    AppColors.brand700,
                  ),
                  _miniChip(
                    'Half: ${Formatters.toInt(cls['half_card_count'])}',
                    AppColors.surfaceAmber,
                    const Color(0xFFB45309),
                  ),
                  _miniChip(
                    'Free: ${Formatters.toInt(cls['free_card_count'])}',
                    AppColors.surfaceBlue,
                    const Color(0xFF1D4ED8),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _incomeCol(
                      'This Month',
                      Formatters.formatMoney(
                        cls['selected_month_income'],
                        currency: clsCurrency,
                      ),
                      AppColors.brand700,
                    ),
                  ),
                  Expanded(
                    child: _incomeCol(
                      'Past Month',
                      Formatters.formatMoney(
                        cls['previous_month_income'],
                        currency: clsCurrency,
                      ),
                      AppColors.darkForest,
                    ),
                  ),
                  Expanded(
                    child: _incomeCol(
                      'All-Time',
                      Formatters.formatMoney(
                        cls['all_time_income'],
                        currency: clsCurrency,
                      ),
                      AppColors.darkMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReceiptsSection(List<dynamic> classWise, String currency) {
    final summary = (_paymentsData['summary'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final payments =
        (_paymentsData['payments'] as List<dynamic>?) ?? <dynamic>[];
    final payCurrency = (summary['currency'] ?? currency).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Class Filter Pills
        if (classWise.isNotEmpty) ...[
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _receiptClassPill('All Classes', null),
                ...classWise.map((raw) {
                  final c = raw as Map<String, dynamic>;
                  return _receiptClassPill(
                    (c['class_name'] ?? 'Class').toString(),
                    Formatters.toInt(c['class_id']),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Receipts Summary Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surfaceMint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.brand200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _receiptStat('Paid', '${Formatters.toInt(summary['paid_count'])}'),
              _receiptStat(
                'Unpaid',
                '${Formatters.toInt(summary['unpaid_count'])}',
              ),
              _receiptStat(
                'Collected',
                Formatters.formatMoney(
                  summary['total_collected'],
                  currency: payCurrency,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (payments.isEmpty)
          const EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: 'No fee payments recorded',
            subtitle:
                'No student fee receipts were recorded for the selected month and class.',
          )
        else
          ...payments.map((raw) {
            final p = raw as Map<String, dynamic>;
            final student = (p['student'] as Map<String, dynamic>?) ??
                <String, dynamic>{};
            final cls = (p['school_class'] as Map<String, dynamic>?) ??
                <String, dynamic>{};
            final fullName = (student['full_name'] ?? 'Student').toString();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.inputBorder.withValues(alpha: 0.75),
                ),
              ),
              child: Row(
                children: [
                  StudentAvatar(
                    avatarUrl: student['avatar_url']?.toString(),
                    fullName: fullName,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkForest,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (cls['name'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.darkMuted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              (p['receipt_no'] ?? '—').toString(),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brand700,
                              ),
                            ),
                            Text(
                              '• ${Formatters.formatPaymentMethod(p['payment_method']?.toString())}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.darkMuted,
                              ),
                            ),
                            Text(
                              '• ${Formatters.formatShortDate(p['paid_at']?.toString())}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.darkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.formatMoney(
                          p['amount'],
                          currency: (p['currency'] ?? payCurrency).toString(),
                        ),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brand700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      CardTypeBadge(paymentType: p['payment_type']?.toString()),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _receiptClassPill(String label, int? id) {
    final active = _receiptClassId == id;
    return GestureDetector(
      onTap: () {
        if (_receiptClassId == id) return;
        setState(() => _receiptClassId = id);
        _reloadReceiptsOnly();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.darkForest : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AppColors.darkForest : AppColors.inputBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.darkMuted,
          ),
        ),
      ),
    );
  }

  Widget _smallMetric(String label, String value, Color bg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.darkMuted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.darkForest,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardCountTile(String label, int count, Color bg, Color fg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniChip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

  Widget _incomeCol(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.darkMuted,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _receiptStat(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.darkForest,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.darkMuted,
          ),
        ),
      ],
    );
  }
}
