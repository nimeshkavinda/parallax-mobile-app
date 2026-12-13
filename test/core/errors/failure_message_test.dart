import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/errors/failure_message.dart';

void main() {
  group('failureMessage without thing', () {
    final cases = <AppFailure, String>{
      const NetworkFailure():
          "Can't reach the server. Check your connection and try again.",
      const UnauthorizedFailure(): 'Wrong email or password.',
      const NotFoundFailure(): "We couldn't find that.",
      const ServerFailure():
          'Something went wrong on our side. Try again in a moment.',
      const StorageFailure(): "Couldn't save the file.",
      const MissingViewerFailure(): "No app can open this file.",
      const PermissionFailure(): "The app doesn't have permission to do that.",
      const UnknownFailure(): 'Something went wrong. Try again.',
    };
    cases.forEach((failure, copy) {
      test('${failure.runtimeType}', () {
        expect(failureMessage(failure), copy);
      });
    });
  });

  group('failureMessage with thing', () {
    final cases = <AppFailure, String>{
      const NetworkFailure():
          "Can't reach the server. Check your connection and try again.",
      const UnauthorizedFailure(): 'Wrong email or password.',
      const NotFoundFailure(): "Can't load orders.",
      const ServerFailure(): "Can't load orders.",
      const StorageFailure(): "Couldn't save the file.",
      const MissingViewerFailure(): "No app can open this file.",
      const PermissionFailure(): "The app doesn't have permission to do that.",
      const UnknownFailure(): "Can't load orders.",
    };
    cases.forEach((failure, copy) {
      test('${failure.runtimeType}', () {
        expect(failureMessage(failure, thing: 'orders'), copy);
      });
    });
  });

  test('loadFailedMessage names the thing', () {
    expect(loadFailedMessage('dashboard'), "Can't load dashboard.");
  });
}
