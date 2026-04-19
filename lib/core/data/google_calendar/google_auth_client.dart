import 'package:http/http.dart' as http;

/// HTTP client that injects Google auth headers into every request.
/// Used by [GoogleCalendarService] to call Google Calendar API.
class GoogleAuthClient extends http.BaseClient {
  GoogleAuthClient(this._headers);

  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}
