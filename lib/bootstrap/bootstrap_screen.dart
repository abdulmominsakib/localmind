import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/theme/colors.dart';
import '../core/utils/locale_utils.dart';
import '../l10n/app_localizations.dart';
import 'bootstrap_state.dart';
import 'components/splash_footer.dart';
import 'components/splash_logo.dart';

/// The animated splash. The native launch screen shows the line-art brain on
/// the splash color (`splash_background`/`splash_brain` on Android,
/// `SplashBackground`/`LaunchBrain` on iOS); this screen starts from the same
/// brain in the same place and dissolves it into the scrambling ASCII logo.
class BootstrapScreen extends StatelessWidget {
  final BootstrapState state;
  final VoidCallback? onRetry;
  final Locale? locale;

  /// Shows the startup stage under the logo. Off while the splash is
  /// playing its intro, so a fast start never flashes status text.
  final bool showStatus;

  const BootstrapScreen({
    super.key,
    required this.state,
    this.onRetry,
    this.locale,
    this.showStatus = true,
  });

  /// When the wordmark fades in: as the scrambled logo settles.
  static const wordmarkDelay = Duration(milliseconds: 1100);

  String _stageMessage(AppLocalizations l10n) {
    switch (state.stage) {
      case BootstrapStage.initializing:
        return l10n.initializing;
      case BootstrapStage.preparingApp:
        return l10n.preparing_app;
      case BootstrapStage.initializingServices:
        return l10n.initializing_services;
      case BootstrapStage.configuringServer:
        return l10n.configuring_server;
      case BootstrapStage.done:
        return l10n.ready;
      case BootstrapStage.error:
        return l10n.startup_failed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final isDark = brightness == Brightness.dark;
    final requestedLocale =
        this.locale ?? WidgetsBinding.instance.platformDispatcher.locale;
    final locale =
        findSupportedLocale(
          requestedLocale.toLanguageTag(),
          AppLocalizations.supportedLocales,
        ) ??
        const Locale('en');

    return Localizations(
      locale: locale,
      delegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          final isError = state.stage == BootstrapStage.error;
          final footer = SplashFooter(
            title: l10n.app_name,
            status: _stageMessage(l10n),
            isDark: isDark,
            isError: isError,
            error: state.error,
            onRetry: onRetry,
            showStatus: showStatus,
          );
          return Directionality(
            textDirection: locale.languageCode.startsWith('ar')
                ? TextDirection.rtl
                : TextDirection.ltr,
            // The splash sits above MaterialApp: give the logo the theme it
            // reads its colors from, and keep the system bars readable.
            child: Theme(
              data: ThemeData(brightness: brightness),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                  statusBarBrightness: brightness,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                ),
                child: Material(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.lightBackground,
                  child: Cue.onMount(
                    motion: .smooth(),
                    child: isError
                        // Startup failed: no handoff to line up with, so make
                        // room for the error and its retry.
                        ? SafeArea(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const .symmetric(horizontal: 32),
                                child: Column(
                                  mainAxisSize: .min,
                                  children: [
                                    SplashLogo(semanticLabel: l10n.app_name),
                                    const SizedBox(height: 8),
                                    footer,
                                  ],
                                ),
                              ),
                            ),
                          )
                        // The logo is centred on the whole screen, where the
                        // native splash draws it; the rest hangs below it.
                        : Stack(
                            children: [
                              Center(
                                child: SplashLogo(semanticLabel: l10n.app_name),
                              ),
                              Positioned(
                                left: 32,
                                right: 32,
                                top:
                                    (MediaQuery.sizeOf(context).height +
                                            SplashLogo.size.height) /
                                        2 +
                                    8,
                                child: footer,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
