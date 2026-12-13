import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/api_client.dart';
import '../../services/teacher_api_service.dart';
import '../../widgets/teacher_ui_components.dart';

class StudentsTab extends StatefulWidget {
  final TeacherApiService teacherApi;
  final VoidCallback onUnauthorized;

  const StudentsTab({
    super.key,
    required this.teacherApi,
    required this.onUnauthorized,
  });

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  bool _loading = true;
  String? _error;
  List<dynamic> _students = <dynamic>[];
  List<Map<String, dynamic>> _classOptions = <Map<String, dynamic>>[];
  int? _selectedClassId;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    await Future.wait([_loadClassOptions(), _loadStudents()]);
  }

  Future<void> _loadClassOptions() async {
    try {
      final res = await widget.teacherApi.getClasses();
      final classes = (res['classes'] as List<dynamic>?) ?? <dynamic>[];
      if (!mounted) return;
      setState(() {
        _classOptions = classes.whereType<Map<String, dynamic>>().toList();
      });
    } catch (_) {
      // Non-critical filter pills
    }
  }

  Future<void> _loadStudents() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.teacherApi.getStudents(
        search: _searchController.text,
        schoolClassId: _selectedClassId,
      );
      if (!mounted) return;
      setState(() => _students = list);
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

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadStudents);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadInitial,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 112),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Students', style: AppTheme.serifHeading(fontSize: 24)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.brand50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.brand200),
                ),
                child: Text(
                  '${_students.length} students',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Students enrolled across your delivered classes.',
            style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
          ),
          const SizedBox(height: 14),

          // Search Box
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            style: const TextStyle(fontSize: 14, color: AppColors.darkForest),
            decoration: InputDecoration(
              hintText: 'Search by name, code, email or phone...',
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
                        _loadStudents();
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),

          // Class Filter Pills
          if (_classOptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _classPill('All Classes', null),
                  ..._classOptions.map(
                    (c) => _classPill(
                      (c['name'] ?? 'Class').toString(),
                      Formatters.toInt(c['id']),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null)
            ErrorRetryCard(message: _error!, onRetry: _loadStudents)
          else if (_students.isEmpty)
            const EmptyStateCard(
              icon: Icons.groups_outlined,
              title: 'No students found',
              subtitle:
                  'Try adjusting your search or class filter to see enrolled students.',
            )
          else
            ..._students.map((raw) {
              final student = raw as Map<String, dynamic>;
              final fullName = (student['full_name'] ?? 'Student').toString();
              final code = student['student_code']?.toString();
              final contact = student['contact_no']?.toString();
              final email = student['email']?.toString();
              final enrollments =
                  (student['enrollments'] as List<dynamic>?) ?? <dynamic>[];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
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
                        StudentAvatar(
                          avatarUrl: student['avatar_url']?.toString(),
                          fullName: fullName,
                          size: 48,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      fullName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkForest,
                                      ),
                                    ),
                                  ),
                                  if (code != null && code.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.canvas,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.inputBorder,
                                        ),
                                      ),
                                      child: Text(
                                        code,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.darkForest,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              if (contact != null && contact.isNotEmpty)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.phone_outlined,
                                      size: 13,
                                      color: AppColors.darkMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      contact,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.darkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              if (email != null && email.isNotEmpty)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.mail_outline_rounded,
                                      size: 13,
                                      color: AppColors.darkMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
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
                      ],
                    ),

                    if (enrollments.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: enrollments.map((enRaw) {
                            final en = enRaw as Map<String, dynamic>;
                            final clsName =
                                (en['school_class'] as Map<String, dynamic>?)?[
                                            'name']
                                        ?.toString() ??
                                    'Class';
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.class_outlined,
                                    size: 14,
                                    color: AppColors.brand600,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      clsName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkForest,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  CardTypeBadge(
                                    paymentType: en['payment_type']?.toString(),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _classPill(String label, int? classId) {
    final active = _selectedClassId == classId;
    return GestureDetector(
      onTap: () {
        if (_selectedClassId == classId) return;
        setState(() => _selectedClassId = classId);
        _loadStudents();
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
}
