import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why a picture tag has no image (yet).
enum PictureTagState {
  /// Being drawn now.
  drawing,

  /// The image model failed; [PictureTagStatus.failureCode] says why.
  failed,

  /// Picture tags are on but no image model is chosen, or it is gone.
  noModel,

  /// Temporary chats do not keep files, so their tags are not drawn.
  temporary,
}

class PictureTagStatus {
  const PictureTagStatus(this.state, {this.failureCode});

  final PictureTagState state;

  /// An `ImageGenerationFailure.code` for [PictureTagState.failed].
  final String? failureCode;
}

/// In-memory drawing state of picture tags, by message id and tag index.
///
/// Only images are saved. A tag with no image and no entry here (after a
/// restart, say) reads as not drawn and offers a retry.
final pictureTagStatusProvider =
    NotifierProvider<
      PictureTagStatusNotifier,
      Map<String, Map<int, PictureTagStatus>>
    >(PictureTagStatusNotifier.new);

class PictureTagStatusNotifier
    extends Notifier<Map<String, Map<int, PictureTagStatus>>> {
  @override
  Map<String, Map<int, PictureTagStatus>> build() => const {};

  void set(String messageId, Iterable<int> indexes, PictureTagStatus status) {
    final current = {...?state[messageId]};
    for (final index in indexes) {
      current[index] = status;
    }
    state = {...state, messageId: current};
  }

  void clear(String messageId, int index) {
    final current = state[messageId];
    if (current == null || !current.containsKey(index)) return;
    final next = {...current}..remove(index);
    state = {...state}
      ..remove(messageId)
      ..addAll(next.isEmpty ? const {} : {messageId: next});
  }

  /// Drops [messageId]'s `drawing` entries, keeping failures on screen.
  void finish(String messageId) {
    final current = state[messageId];
    if (current == null) return;
    final next = {
      for (final entry in current.entries)
        if (entry.value.state != PictureTagState.drawing)
          entry.key: entry.value,
    };
    state = {...state}
      ..remove(messageId)
      ..addAll(next.isEmpty ? const {} : {messageId: next});
  }
}
