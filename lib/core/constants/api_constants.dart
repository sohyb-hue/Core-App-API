class ApiConstants {
  ApiConstants._();

  // العنوان الأساسي للخادم الحي المستضاف (الأسبوع الخامس)
  static const String baseUrl = 'http://sohyb.runasp.net';

  // نقاط نهاية المصادقة
  static const String register = '/api/Auth/register';
  static const String login = '/api/Auth/login';
  static const String me = '/api/Auth/me';

  // نقاط نهاية CRUD للطلاب
  static const String students = '/api/Students';
}
