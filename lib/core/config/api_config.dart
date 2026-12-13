/// Centralized Instivra REST API v1 endpoints focused on Sanctum Auth & Teacher Portal
/// matching the live /api-doc specification.
class ApiConfig {
  ApiConfig._();

  /// Defaults to the live Render deployment. Override during local testing with:
  /// flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://instivra.onrender.com/api/v1',
  );

  // Sanctum Authentication endpoints
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';
  static const String logoutAll = '/auth/logout-all';
  static const String changePassword = '/auth/password';

  // Teacher Portal endpoints (scoped strictly to authenticated Teacher)
  static const String teacherDashboard = '/teacher/dashboard';
  static const String teacherIncomeReport = '/teacher/reports/income';
  static const String teacherClasses = '/teacher/classes';
  static String teacherClassDetail(int classId) => '/teacher/classes/$classId';
  static const String teacherStudents = '/teacher/students';
  static const String teacherPayments = '/teacher/payments';
}
