import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/features/memory/data/models/user_memory.dart';
import 'package:localmind/features/memory/utils/memory_prompt_builder.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';

UserMemory _memory(String id, String text) =>
    UserMemory(id: id, text: text, createdAt: DateTime.utc(2026, 11, 30));

void main() {
  group('MemoryPromptBuilder (#114)', () {
    test('adds nothing when the profile and memories are empty', () {
      expect(
        MemoryPromptBuilder.build(profile: '  ', memories: [_memory('a', ' ')]),
        isNull,
      );
      expect(MemoryPromptBuilder.append('Persona', null), 'Persona');
    });

    test('lists the profile and each memory on its own line', () {
      final block = MemoryPromptBuilder.build(
        profile: 'I am Sam, a nurse.',
        memories: [_memory('a', 'Vegetarian'), _memory('b', 'Two\ncats')],
      )!;

      expect(block, contains('About the user:\nI am Sam, a nurse.'));
      expect(block, contains('Saved memories:\n- Vegetarian\n- Two cats'));
    });

    test('stacks after an existing system prompt', () {
      final block = MemoryPromptBuilder.build(
        profile: '',
        memories: [_memory('a', 'Vegetarian')],
      );
      final combined = MemoryPromptBuilder.append('You are a chef.', block)!;

      expect(combined, startsWith('You are a chef.\n\n## '));
      expect(combined, contains('- Vegetarian'));
      expect(MemoryPromptBuilder.append(null, block), block);
    });
  });

  group('AppSettings memory fields', () {
    test('round-trip through JSON', () {
      final restored = AppSettings.fromJson(
        AppSettings(
          memoryEnabled: false,
          memoryProfile: 'Sam',
          memories: [_memory('a', 'Vegetarian')],
        ).toJson(),
      );

      expect(restored.memoryEnabled, isFalse);
      expect(restored.memoryProfile, 'Sam');
      expect(restored.memories.single.id, 'a');
      expect(restored.memories.single.text, 'Vegetarian');
      expect(restored.memories.single.createdAt, DateTime.utc(2026, 11, 30));
    });

    test('older settings default to memory on and empty', () {
      final restored = AppSettings.fromMap({});
      expect(restored.memoryEnabled, isTrue);
      expect(restored.memoryProfile, isEmpty);
      expect(restored.memories, isEmpty);
    });

    test('malformed memory entries are dropped', () {
      expect(
        UserMemory.listFromJson([
          {'id': 'a', 'text': 'ok'},
          {'id': '', 'text': 'no id'},
          {'id': 'b', 'text': '   '},
          'junk',
        ]).map((m) => m.id),
        ['a'],
      );
    });
  });
}
