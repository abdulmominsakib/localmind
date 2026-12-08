import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:localmind/features/chat/data/tools/location_service.dart';

void main() {
  group('LocationService.requestAccess', () {
    test(
      'coalesces concurrent calls onto a single native permission request',
      () async {
        final completer = Completer<LocationPermission>();
        var requestCalls = 0;

        final service = LocationService.forTesting(
          isLocationServiceEnabled: () async => true,
          checkPermission: () async => LocationPermission.denied,
          requestPermission: () {
            requestCalls++;
            return completer.future;
          },
        );

        expect(service.isRequestingAccess, isFalse);

        final first = service.requestAccess();
        final second = service.requestAccess();

        expect(service.isRequestingAccess, isTrue);

        // Let microtasks advance so _requestAccessImpl reaches requestPermission.
        await Future<void>.delayed(Duration.zero);
        expect(requestCalls, 1);

        completer.complete(LocationPermission.whileInUse);

        expect(await first, isTrue);
        expect(await second, isTrue);
        expect(service.isRequestingAccess, isFalse);
        expect(requestCalls, 1);
      },
    );

    test('allows a new request after the previous request finishes', () async {
      var requestCalls = 0;

      final service = LocationService.forTesting(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async {
          requestCalls++;
          return requestCalls == 1
              ? LocationPermission.denied
              : LocationPermission.whileInUse;
        },
      );

      expect(await service.requestAccess(), isFalse);
      expect(service.isRequestingAccess, isFalse);
      expect(await service.requestAccess(), isTrue);
      expect(requestCalls, 2);
    });

    test(
      'returns false instead of crashing on PermissionRequestInProgressException',
      () async {
        final service = LocationService.forTesting(
          isLocationServiceEnabled: () async => true,
          checkPermission: () async => LocationPermission.denied,
          requestPermission: () async {
            throw const PermissionRequestInProgressException(
              'A request for location permissions is already running, '
              'please wait for it to complete before doing another request.',
            );
          },
        );

        expect(await service.requestAccess(), isFalse);
        expect(service.isRequestingAccess, isFalse);
      },
    );
  });
}
