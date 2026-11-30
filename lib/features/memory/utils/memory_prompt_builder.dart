import '../data/models/user_memory.dart';

/// Builds the system-prompt block that carries the user's profile and saved
/// memories into every chat (#114).
class MemoryPromptBuilder {
  MemoryPromptBuilder._();

  /// Returns null when there is nothing to add.
  static String? build({
    required String profile,
    required List<UserMemory> memories,
  }) {
    final about = profile.trim();
    final facts = memories
        .map((m) => m.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (about.isEmpty && facts.isEmpty) return null;

    final buffer = StringBuffer(
      '## What you know about the user\n'
      'The user shared this so you remember it across chats. Use it when it '
      'is relevant, and do not repeat it back unless asked.',
    );
    if (about.isNotEmpty) {
      buffer
        ..write('\n\nAbout the user:\n')
        ..write(about);
    }
    if (facts.isNotEmpty) {
      buffer.write('\n\nSaved memories:');
      for (final fact in facts) {
        buffer.write('\n- ${fact.replaceAll('\n', ' ')}');
      }
    }
    return buffer.toString();
  }

  /// Appends [memoryBlock] after [systemContent].
  static String? append(String? systemContent, String? memoryBlock) {
    if (memoryBlock == null || memoryBlock.isEmpty) return systemContent;
    if (systemContent == null || systemContent.trim().isEmpty) {
      return memoryBlock;
    }
    return '$systemContent\n\n$memoryBlock';
  }
}
