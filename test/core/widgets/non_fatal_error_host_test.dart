import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/widgets/non_fatal_error_host.dart';
import 'package:localmind/l10n/app_localizations.dart';

void main() {
  testWidgets('shows a connection error snackbar for recoverable errors', (
    tester,
  ) async {
    final controller = StreamController<Object>.broadcast();
    addTearDown(controller.close);

    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) =>
            NonFatalErrorHost(errors: controller.stream, child: child!),
        home: const Scaffold(body: SizedBox()),
      ),
    );

    controller.add(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        type: DioExceptionType.connectionTimeout,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Connection error. Check your server.'), findsOneWidget);
  });
}
