import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/features/personas/data/models/persona.dart';
import 'package:localmind/features/personas/providers/personas_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _coder = Persona(
  id: 'coder',
  name: 'Coder',
  emoji: '💻',
  systemPrompt: 'Write code.',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

class _Personas extends PersonasNotifier {
  @override
  Future<List<Persona>> build() async => [_coder];
}

/// The Default Persona setting was saved but never applied to chats (#165).
void main() {
  Future<ProviderContainer> containerWith({String? defaultPersonaId}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        personasNotifierProvider.overrideWith(_Personas.new),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(settingsProvider.notifier)
        .setDefaultPersona(defaultPersonaId);
    await container.read(personasNotifierProvider.future);
    return container;
  }

  test('new chats start with the default persona', () async {
    final container = await containerWith(defaultPersonaId: 'coder');

    container.read(selectedPersonasProvider);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(selectedPersonasProvider).map((p) => p.id), [
      'coder',
    ]);
  });

  test('resetting returns to the default, not to nothing', () async {
    final container = await containerWith(defaultPersonaId: 'coder');
    final notifier = container.read(selectedPersonasProvider.notifier);

    notifier.clear();
    notifier.resetToDefault();

    expect(container.read(selectedPersonasProvider).single.id, 'coder');
  });

  test('choosing none clears the default persona selection', () async {
    final container = await containerWith(defaultPersonaId: 'coder');
    container.read(selectedPersonasProvider);

    container.read(settingsProvider.notifier).setDefaultPersona(null);

    expect(container.read(settingsProvider).defaultPersonaId, isNull);
    expect(container.read(selectedPersonasProvider), isEmpty);
  });

  test('without a default nothing is preselected', () async {
    final container = await containerWith();

    expect(container.read(selectedPersonasProvider), isEmpty);
  });
}
