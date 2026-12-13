import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../services/api_client.dart';
import '../services/teacher_api_service.dart';
import '../widgets/teacher_ui_components.dart';

class ClassDetailScreen extends StatefulWidget {
  final TeacherApiService teacherApi;
  final int classId;
  final String className;
  final String initialBillingMonth;

  const ClassDetailScreen({
    super.key,
    required this.teacherApi,
    required this.classId,
    required this.className,
    required this.initialBillingMonth,
  });

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  late String _billingMonth;
  String _statusFilter = 'all'; // all | paid | unpaid
  final _searchController = TextEditingController();
  Timer? _debounce;

  bool _loading = true;
  String? _error;
  Map<String, dynamic> _data = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _billingMonth = widget.initialBillingMonth;
    _loadDetail();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.teacherApi.getClassDetail(
        widget.classId,
        billingMonth: _billingMonth,
        status: _statusFilter,
        search: _searchController.text,
      );
      if (!mounted) return;
      setState(() => _data = res);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _shiftMonth(int delta) {
    setState(() => _billingMonth = Formatters.shiftMonth(_billingMonth, delta));
    _loadDetail();
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadDetail);
  }

  @override
  Widget build(BuildContext context) {
    final schoolClass = (_data['school_class'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final summary = (_data['summary'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final students = (_data['students'] as List<dynamic>?) ?? <dynamic>[];

    final gradeName = (schoolClass['grade'] as Map<String, dynamic>?)?['name']
        ?.toString();
    final subjectName =
        (schoolClass['subject'] as Map<String, dynamic>?)?['name']?.toString();

    final totalStudents = Formatters.toInt(summary['total_students']);
    final paidCount = Formatters.toInt(summary['paid_count']);
    final unpaidCount = Formatters.toInt(summary['unpaid_count']);
    final currency = (summary['currency'] ?? 'LKR').toString();
    final rate =
        totalStudents > 0 ? ((paidCount / totalStudents) * 100).round() : 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (schoolClass['name'] ?? widget.className).toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.darkForest,
              ),
            ),
            if (gradeName != null || subjectName != null)
              Text(
                [?gradeName, ?subjectName].join(' • '),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brand600,
                ),
              ),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.brand500,
        onRefresh: _loadDetail,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Month Switcher
            Center(
              child: MonthSwitcherPill(
                billingMonth: _billingMonth,
                onPrevious: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
              ),
            ),
            const SizedBox(height: 16),

            // Class Summary Card with Collection Gauge
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.brand100.withValues(alpha: 0.9),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkForest.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CollectionProgressRing(
                    percentage: rate,
                    size: 74,
                    strokeWidth: 8,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Collected (${Formatters.formatBillingMonthLabel(_billingMonth)})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Formatters.formatMoney(
                            summary['total_collected'],
                            currency: currency,
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkForest,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _miniPill(
                              '$paidCount Paid',
                              AppColors.brand50,
                              AppColors.brand700,
                            ),
                            _miniPill(
                              '$unpaidCount Unpaid',
                              AppColors.errorBg,
                              AppColors.errorText,
                            ),
                            _miniPill(
                              'Pending: ${Formatters.formatMoney(summary['total_pending'], currency: currency)}',
                              AppColors.surfaceAmber,
                              const Color(0xFFB45309),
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

            // Search Input
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(fontSize: 14, color: AppColors.darkForest),
              decoration: InputDecoration(
                hintText: 'Search student by name, code, phone...',
                fillColor: Colors.white,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.inputIcon,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _loadDetail();
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 12),

            // Status Filter Chips (All | Paid | Unpaid)
            Row(
              children: [
                _filterChip('All ($totalStudents)', 'all'),
                const SizedBox(width: 8),
                _filterChip('Paid ($paidCount)', 'paid'),
                const SizedBox(width: 8),
                _filterChip('Unpaid ($unpaidCount)', 'unpaid'),
              ],
            ),

            const SizedBox(height: 16),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.brand500),
                ),
              )
            else if (_error != null)
              ErrorRetryCard(message: _error!, onRetry: _loadDetail)
            else if (students.isEmpty)
              const EmptyStateCard(
                icon: Icons.people_outline_rounded,
                title: 'No students found',
                subtitle:
                    'No enrolled students match the current filter for this billing month.',
              )
            else
              ...students.map((raw) {
                final row = raw as Map<String, dynamic>;
                final student = (row['student'] as Map<String, dynamic>?) ??
                    <String, dynamic>{};
                final payment = row['payment'] as Map<String, dynamic>?;
                final isPaid = row['is_paid'] == true;
                final fullName = (student['full_name'] ?? 'Student').toString();
                final studentCode = student['student_code']?.toString();
                final contactNo = student['contact_no']?.toString();
                final paymentType = row['payment_type']?.toString();
                final rowCurrency = (row['currency'] ?? currency).toString();
                final paidAmount = payment?['amount'];
                final amountToShow = isPaid ? paidAmount : row['expected_amount'];

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isPaid
                          ? AppColors.brand200.withValues(alpha: 0.7)
                          : AppColors.inputBorder.withValues(alpha: 0.8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkForest.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StudentAvatar(
                        avatarUrl: student['avatar_url']?.toString(),
                        fullName: fullName,
                        size: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    fullName,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkForest,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                PaymentStatusBadge(isPaid: isPaid),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (studentCode != null &&
                                    studentCode.isNotEmpty)
                                  Text(
                                    studentCode,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brand700,
                                    ),
                                  ),
                                if (contactNo != null && contactNo.isNotEmpty)
                                  Text(
                                    '• $contactNo',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CardTypeBadge(paymentType: paymentType),
                                Text(
                                  Formatters.formatMoney(
                                    amountToShow,
                                    currency: rowCurrency,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: isPaid
                                        ? AppColors.brand700
                                        : AppColors.darkForest,
                                  ),
                                ),
                              ],
                            ),
                            if (isPaid && payment != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.canvas,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Receipt: ${payment['receipt_no'] ?? '—'}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkMuted,
                                      ),
                                    ),
                                    Text(
                                      '${Formatters.formatPaymentMethod(payment['payment_method']?.toString())} • ${Formatters.formatShortDate(payment['paid_at']?.toString())}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.darkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final active = _statusFilter == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_statusFilter == value) return;
          setState(() => _statusFilter = value);
          _loadDetail();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.darkForest : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? AppColors.darkForest : AppColors.inputBorder,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.darkMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniPill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
}
