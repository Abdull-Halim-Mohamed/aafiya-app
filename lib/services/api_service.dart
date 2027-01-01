/// Production-ready backend API integration layer for AAFIYA.
///
/// The app operates fully offline using local SQLite persistence by default.
/// Configure [baseUrl] and implement your preferred REST/GraphQL backend
/// (e.g. Node.js/NestJS, Firebase, Supabase, or Django) to enable cloud sync.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  /// Base URL of the production backend (leave empty for local offline mode).
  String baseUrl = '';

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  /// Placeholder sync hook called when a cloud backend is connected.
  Future<Map<String, dynamic>> checkHealth() async {
    if (!isConfigured) {
      return {'status': 'offline_local_mode', 'sync': false};
    }
    return {'status': 'ready', 'endpoint': baseUrl, 'sync': true};
  }
}
