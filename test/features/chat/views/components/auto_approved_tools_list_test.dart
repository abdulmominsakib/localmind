import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_grant.dart';
import 'package:localmind/features/chat/views/components/auto_approved_tools_list.dart';
import 'package:localmind/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'keys remove buttons by ValueKey(ToolGrant) and triggers onRemove',
    (tester) async {
      const homeSearch = ToolGrant(
        providerType: ToolProviderType.mcp,
        toolName: 'search',
        serverLabel: 'Home',
        serverUrl: 'http://home.test/mcp',
      );
      const workSearch = ToolGrant(
        providerType: ToolProviderType.mcp,
        toolName: 'search',
        serverLabel: 'Work',
        serverUrl: 'http://work.test/mcp',
      );
      final removed = <ToolGrant>[];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AutoApprovedToolsList(
              title: 'Auto-approved tools',
              tools: const [homeSearch, workSearch],
              onRemove: removed.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey(homeSearch)), findsOneWidget);
      expect(find.byKey(const ValueKey(workSearch)), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey(homeSearch)));
      await tester.pump();

      expect(removed, [homeSearch]);
    },
  );
}
