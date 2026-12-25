import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// System bar icons that stay readable on a background of [brightness].
SystemUiOverlayStyle systemBarsStyleFor(Brightness brightness) {
  final icons = brightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: brightness,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
  );
}

/// Default system bar style for the whole app, taken from the theme.
///
/// Screens without an [AppBar], such as chat, set no style of their own and
/// would otherwise keep whatever the previous screen left behind. An [AppBar]
/// or [AnnotatedRegion] further down still wins.
class SystemBarsStyle extends StatelessWidget {
  final Widget child;

  const SystemBarsStyle({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBarsStyleFor(Theme.of(context).brightness),
      child: child,
    );
  }
}
