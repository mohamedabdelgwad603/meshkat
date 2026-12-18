import 'package:dio/dio.dart';

// Lets the caller stop a file download that is still running.
class DownloadCancelToken {
  final CancelToken _token = CancelToken();

  // Returns the Dio token the HTTP client listens to.
  CancelToken get dioToken => _token;

  // Tells whether the download was stopped.
  bool get isCancelled => _token.isCancelled;

  // Stops the download; the partial file is discarded.
  void cancel() {
    if (!_token.isCancelled) _token.cancel();
  }
}
