class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  String? errorFor(String field) => fieldErrors[field]?.first;

  @override
  String toString() => message;
}
