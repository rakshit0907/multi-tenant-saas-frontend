import 'package:http/http.dart' as http;

/// Wraps another client so a request fails with a TimeoutException
/// instead of waiting forever when the server cannot be reached.
class TimeoutClient extends http.BaseClient {
  TimeoutClient(
    this._inner, {
    this.timeout = const Duration(seconds: 30),
    this.uploadTimeout = const Duration(minutes: 5),
  });

  final http.Client _inner;
  final Duration timeout;
  final Duration uploadTimeout;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final limit = request is http.MultipartRequest ? uploadTimeout : timeout;

    return _inner.send(request).timeout(limit);
  }

  @override
  void close() => _inner.close();
}
