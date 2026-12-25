import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/theme/app_theme.dart';
import 'package:localmind/core/widgets/system_bars_style.dart';

void main() {
  testWidgets('a screen without an app bar resets the previous style', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: AppTheme.lightTheme,
        builder: (context, child) => SystemBarsStyle(child: child!),
        home: Scaffold(appBar: AppBar(backgroundColor: Colors.black)),
      ),
    );
    await tester.pumpAndSettle();
    // The screen's own app bar wins over the app default.
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);

    navigator.currentState!.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const Scaffold()),
    );
    await tester.pumpAndSettle();
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });
}
