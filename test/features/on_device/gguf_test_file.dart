import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Writes a minimal GGUF v3 header (metadata and tensor infos, no weights).
///
/// [metadata] values may be `String`, `int` (written as uint32),
/// `List<String>`, or [GgufUint64].
Future<File> writeGgufHeader(
  File file, {
  Map<String, Object> metadata = const {},
  List<String> tensors = const [],
}) async {
  final out = BytesBuilder();
  void u32(int v) => out.add(
    (ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List(),
  );
  void u64(int v) => out.add(
    (ByteData(8)..setUint64(0, v, Endian.little)).buffer.asUint8List(),
  );
  void str(String s) {
    final bytes = utf8.encode(s);
    u64(bytes.length);
    out.add(bytes);
  }

  out.add(ascii.encode('GGUF'));
  u32(3);
  u64(tensors.length);
  u64(metadata.length);
  metadata.forEach((key, value) {
    str(key);
    switch (value) {
      case String s:
        u32(8);
        str(s);
      case GgufUint64(:final value):
        u32(10);
        u64(value);
      case int v:
        u32(4);
        u32(v);
      case List<String> items:
        u32(9);
        u32(8);
        u64(items.length);
        items.forEach(str);
      default:
        throw ArgumentError('Unsupported metadata value: $value');
    }
  });
  for (final name in tensors) {
    str(name);
    u32(2); // dims
    u64(16);
    u64(16);
    u32(0); // f32
    u64(0); // data offset
  }
  await file.writeAsBytes(out.toBytes());
  return file;
}

class GgufUint64 {
  const GgufUint64(this.value);
  final int value;
}

/// A Qwen3.5 GGUF holding only the MTP draft layer (block 24 of 24+1).
Future<File> writeMtpOnlyQwen35Gguf(File file) => writeGgufHeader(
  file,
  metadata: {
    'general.architecture': 'qwen35',
    'tokenizer.ggml.tokens': List.generate(2000, (i) => 'tok$i'),
    'qwen35.block_count': 25,
    'qwen35.nextn_predict_layers': 1,
  },
  tensors: [
    'token_embd.weight',
    'output_norm.weight',
    'blk.24.attn_norm.weight',
    'blk.24.nextn.eh_proj.weight',
  ],
);
