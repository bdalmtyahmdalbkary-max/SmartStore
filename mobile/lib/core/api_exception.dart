/// استثناء موحّد يمثّل أي فشل قادم من الـ API أو من الشبكة،
/// ويحمل رسائل التحقق لكل حقل حتى تعرضها الشاشات بجانب الحقول.
class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    Map<String, List<String>>? fieldErrors,
  }) : fieldErrors = fieldErrors ?? const {};

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  /// أول رسالة تحقق مرتبطة بالحقل المطلوب (إن وُجدت).
  String? errorFor(String field) {
    final List<String>? messages = fieldErrors[field];
    if (messages == null || messages.isEmpty) return null;
    return messages.first;
  }

  bool get isValidationError => fieldErrors.isNotEmpty;

  @override
  String toString() => message;
}