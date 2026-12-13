import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/api_client.dart';
import '../../services/teacher_api_service.dart';
import '../../widgets/teacher_ui_components.dart';
import '../class_detail_screen.dart';

class ClassesTab extends StatefulWidget {
  final TeacherApiService teacherApi;
  final VoidCallback onUnauthorized;

  const ClassesTab({
    super.key,
    required this.teacherApi,
    required this.onUnauthorized,
  });

  @override
  State<ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends State<ClassesTab> {
  String _billingMonth = Formatters.currentBillingMonth();
  bool _loading = true;
  String? _error;
  List<dynamic> _classes = <dynamic>[];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data =
          await widget.teacherApi.getClasses(billingMonth: _billingMonth);
      if (!mounted) return;
      setState(() {
        _classes = (data['classes'] as List<dynamic>?) ?? <dynamic>[];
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

  void _shiftMonth(int delta) {
    setState(() => _billingMonth = Formatters.shiftMonth(_billingMonth, delta));
    _loadClasses();
  }

  @override
  Widget build(BuildContext context) {
    int totalEnrolled = 0;
    double totalCollected = 0;
    for (final raw in _classes) {
      if (raw is Map<String, dynamic>) {
        totalEnrolled += Formatters.toInt(raw['enrollments_count']);
        totalCollected += Formatters.toDouble(raw['collected_amount']);
      }
    }

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadClasses,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
        children: [
          Text(
            'My Classes',
            style: AppTheme.serifHeading(fontSize: 24),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap any class to view enrolled students and monthly fee roster.',
            style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
          ),
          const SizedBox(height: 14),

          Align(
            alignment: Alignment.centerLeft,
            child: MonthSwitcherPill(
              billingMonth: _billingMonth,
              onPrevious: () => _shiftMonth(-1),
              onNext: () => _shiftMonth(1),
            ),
          ),
          const SizedBox(height: 14),

          // Summary Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceMint,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.brand200.withValues(alpha: 0.7)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stripMetric('Classes', '${_classes.length}'),
                _divider(),
                _stripMetric('Enrollments', '$totalEnrolled'),
                _divider(),
                _stripMetric(
                  'Collected',
                  Formatters.formatMoney(totalCollected),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null)
            ErrorRetryCard(message: _error!, onRetry: _loadClasses)
          else if (_classes.isEmpty)
            const EmptyStateCard(
              icon: Icons.school_outlined,
              title: 'No classes assigned yet',
              subtitle:
                  'Your delivered classes will appear here once configured by your institute admin.',
            )
          else
            ..._classes.map((raw) {
              final cls = raw as Map<String, dynamic>;
              final id = Formatters.toInt(cls['id']);
              final name = (cls['name'] ?? 'Class').toString();
              final grade =
                  (cls['grade'] as Map<String, dynamic>?)?['name']?.toString();
              final subject = (cls['subject'] as Map<String, dynamic>?)?['name']
                  ?.toString();
              final paymentType = cls['payment_type'] as Map<String, dynamic>?;
              final enrolled = Formatters.toInt(cls['enrollments_count']);
              final paid = Formatters.toInt(cls['paid_count']);
              final unpaid = Formatters.toInt(cls['unpaid_count']);
              final currency = (cls['currency'] ?? 'LKR').toString();
              final rate = enrolled > 0 ? ((paid / enrolled) * 100).round() : 0;

              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ClassDetailScreen(
                        teacherApi: widget.teacherApi,
                        classId: id,
                        className: name,
                        initialBillingMonth: _billingMonth,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.inputBorder.withValues(alpha: 0.8),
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
                      // Tags row
                      Row(
                        children: [
                          if (grade != null)
                            _tag(grade, AppColors.brand50, AppColors.brand700),
                          if (grade != null && subject != null)
                            const SizedBox(width: 6),
                          if (subject != null)
                            _tag(subject, AppColors.surfaceBlue,
                                const Color(0xFF1D4ED8)),
                          const Spacer(),
                          Text(
                            '$enrolled students',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkForest,
                        ),
                      ),

                      if (paymentType != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Full Card: ${Formatters.formatMoney(paymentType['full_card_amount'], currency: currency)}  •  Half Card: ${Formatters.formatMoney(paymentType['half_card_amount'], currency: currency)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.darkMuted,
                          ),
                        ),
                      ],

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$paid Paid • $unpaid Unpaid',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkForest,
                            ),
                          ),
                          Text(
                            '$rate%',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brand700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (rate / 100.0).clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: AppColors.brand100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.brand500,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Collected',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkMuted,
                                ),
                              ),
                              Text(
                                Formatters.formatMoney(
                                  cls['collected_amount'],
                                  currency: currency,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brand700,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.darkForest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View Roster',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 5),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: AppColors.brand400,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _stripMetric(String label, String value) {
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
        const SizedBox(height: 2),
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

  Widget _divider() {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.brand200,
    );
  }

  Widget _tag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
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
