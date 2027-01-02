import 'package:cue/cue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/routes/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../views/components/setup_choices.dart';

class OnboardingServerTypeScreen extends ConsumerWidget {
  const OnboardingServerTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Future<void> chooseProvider({required bool cloud}) async {
      final type = await showModalBottomSheet<ServerType>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => SetupProviderList(cloud: cloud),
      );
      if (type != null && context.mounted) {
        context.push(AppRoutes.onboardingSetup, extra: type);
      }
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: Row(
          children: [
            Image.asset('assets/images/logo.webp', width: 24, height: 24),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l10n.onboarding_localmind,
                style: const TextStyle(letterSpacing: 2, fontSize: 14),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.settings_language,
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedGlobe),
            onPressed: () => context.push(AppRoutes.onboardingLanguage),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const .fromLTRB(24, 16, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Cue.onMount(
                motion: .smooth(),
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Actor(
                      acts: [.fadeIn(), .slideY(from: 0.08)],
                      child: Text(
                        l10n.setup_question,
                        textAlign: .center,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: .w800,
                          height: 1.12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Actor(
                      delay: 60.ms,
                      acts: [.fadeIn(), .slideY(from: 0.08)],
                      child: SetupChoice(
                        title: l10n.setup_phone,
                        detail: l10n.setup_phone_detail,
                        icon: HugeIcons.strokeRoundedSmartPhone01,
                        primary: true,
                        onTap: () =>
                            context.push(AppRoutes.onboardingModelDownload),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Actor(
                      delay: 110.ms,
                      acts: [.fadeIn(), .slideY(from: 0.08)],
                      child: SetupChoice(
                        title: l10n.setup_computer,
                        detail:
                            '${l10n.server_type_lm_studio} · ${l10n.server_type_ollama} · ${l10n.server_type_openai_display}',
                        icon: HugeIcons.strokeRoundedComputerTerminal01,
                        onTap: () => chooseProvider(cloud: false),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Actor(
                      delay: 160.ms,
                      acts: [.fadeIn(), .slideY(from: 0.08)],
                      child: SetupChoice(
                        title: l10n.setup_cloud,
                        detail:
                            '${l10n.server_type_openrouter} · ${l10n.server_type_ollama_cloud} · ${l10n.server_type_requesty} · ${l10n.server_type_standard_compute} · ${l10n.server_type_quicksilver_pro}',
                        icon: HugeIcons.strokeRoundedAiCloud,
                        onTap: () => chooseProvider(cloud: true),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: () async {
                        await ref
                            .read(settingsProvider.notifier)
                            .updateSettings(
                              ref
                                  .read(settingsProvider)
                                  .copyWith(hasCompletedOnboarding: true),
                            );
                        if (context.mounted) context.go(AppRoutes.home);
                      },
                      child: Text(l10n.setup_later),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
