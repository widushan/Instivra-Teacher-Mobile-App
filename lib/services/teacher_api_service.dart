import '../core/config/api_config.dart';
import 'api_client.dart';

/// Client for all 6 Teacher Portal endpoints documented on /api-doc:
/// - GET /api/v1/teacher/dashboard
/// - GET /api/v1/teacher/reports/income
/// - GET /api/v1/teacher/classes
/// - GET /api/v1/teacher/classes/{schoolClass}
/// - GET /api/v1/teacher/students
/// - GET /api/v1/teacher/payments
class TeacherApiService {
  final ApiClient _api;

  TeacherApiService(this._api);

  Future<Map<String, dynamic>> getDashboard({String? billingMonth}) async {
    final res = await _api.get(
      ApiConfig.teacherDashboard,
      query: {
        'billing_month': ?billingMonth,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getIncomeReport({
    String? billingMonth,
    int? year,
  }) async {
    final res = await _api.get(
      ApiConfig.teacherIncomeReport,
      query: {
        'billing_month': ?billingMonth,
        'year': ?year,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  Future<List<dynamic>> getClasses({String? billingMonth}) async {
    final res = await _api.get(
      ApiConfig.teacherClasses,
      query: {
        'billing_month': ?billingMonth,
      },
    );
    return (res['data'] as List<dynamic>?) ?? <dynamic>[];
  }

  Future<Map<String, dynamic>> getClassDetail(
    int classId, {
    String? billingMonth,
    String? status,
  }) async {
    final res = await _api.get(
      ApiConfig.teacherClassDetail(classId),
      query: {
        'billing_month': ?billingMonth,
        'status': ?status,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  Future<List<dynamic>> getStudents({String? search}) async {
    final trimmed = search?.trim();
    final res = await _api.get(
      ApiConfig.teacherStudents,
      query: {
        if (trimmed != null && trimmed.isNotEmpty) 'search': trimmed,
      },
    );
    return (res['data'] as List<dynamic>?) ?? <dynamic>[];
  }

  Future<Map<String, dynamic>> getPayments({
    String? billingMonth,
    int? schoolClassId,
  }) async {
    final res = await _api.get(
      ApiConfig.teacherPayments,
      query: {
        'billing_month': ?billingMonth,
        'school_class_id': ?schoolClassId,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }
}
