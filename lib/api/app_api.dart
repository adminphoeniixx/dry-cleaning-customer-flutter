import 'api_client.dart';

/// One client shared by all services so the authenticated token is attached
/// to every protected request.
final ApiClient appApiClient = ApiClient();
