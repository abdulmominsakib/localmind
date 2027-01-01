import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/components/server_logo.dart';
import '../../../../core/models/enums.dart';
import '../../../../l10n/app_localizations.dart';

class SetupChoice extends StatelessWidget {
  const SetupChoice({
    super.key,
    required this.title,
    required this.detail,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });
  final String title;
  final String detail;
  final List<List<dynamic>> icon;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: .circular(16),
        boxShadow: isDark || !primary
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(16),
          side: BorderSide(
            color: primary
                ? colors.primary
                : colors.outline.withValues(alpha: isDark ? 0.65 : 0.85),
            width: primary ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const .symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: primary
                        ? colors.primary
                        : theme.scaffoldBackgroundColor,
                    borderRadius: .circular(12),
                    border: primary
                        ? null
                        : Border.all(
                            color: colors.outline.withValues(alpha: 0.45),
                          ),
                  ),
                  child: Padding(
                    padding: const .all(10),
                    child: HugeIcon(
                      icon: icon,
                      size: 22,
                      color: primary ? colors.onPrimary : colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: .w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.45,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                RotatedBox(
                  quarterTurns: Directionality.of(context) == TextDirection.rtl
                      ? 2
                      : 0,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowRight01,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SetupProviderList extends StatelessWidget {
  const SetupProviderList({super.key, required this.cloud});
  final bool cloud;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = <ServerType, String>{
      if (cloud) ...{
        ServerType.openRouter: l10n.server_type_openrouter,
        ServerType.ollamaCloud: l10n.server_type_ollama_cloud,
        ServerType.requesty: l10n.server_type_requesty,
        ServerType.standardCompute: l10n.server_type_standard_compute,
        ServerType.quickSilverPro: l10n.server_type_quicksilver_pro,
      } else ...{
        ServerType.lmStudio: l10n.server_type_lm_studio,
        ServerType.ollama: l10n.server_type_ollama,
      },
      ServerType.openAICompatible: l10n.server_type_openai_display,
    };
    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const .fromLTRB(12, 0, 12, 16),
        children: [
          Padding(
            padding: const .fromLTRB(16, 0, 16, 12),
            child: Text(
              cloud ? l10n.setup_cloud : l10n.setup_computer,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: .w700),
            ),
          ),
          for (final option in options.entries)
            ListTile(
              leading: ServerLogo(type: option.key),
              title: Text(option.value),
              onTap: () => Navigator.pop(context, option.key),
            ),
          const Divider(),
          ListTile(
            leading: const HugeIcon(icon: HugeIcons.strokeRoundedGithub),
            title: Text(l10n.add_more),
            subtitle: Text(l10n.on_github),
            onTap: () async {
              try {
                if (await launchUrl(
                  Uri.parse('https://github.com/abdulmominsakib/localmind'),
                  mode: LaunchMode.externalApplication,
                )) {
                  return;
                }
              } catch (_) {}
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.could_not_open_github)),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
