import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// What a GGUF header says about the weights a file holds.
///
/// Only the fields LocalMind checks before handing a file to llama.cpp are
/// kept; everything else in the header is skipped.
class GgufHeaderSummary {
  const GgufHeaderSummary({
    required this.architecture,
    required this.nextnPredictLayers,
    required this.splitCount,
    required this.hasFirstTrunkLayer,
  });

  final String? architecture;

  /// `<arch>.nextn_predict_layers`: the multi-token-prediction (MTP / NextN)
  /// draft layers the model declares, 0 when the key is absent.
  final int nextnPredictLayers;

  /// `split.count` for sharded GGUFs, 0 for single-file models.
  final int splitCount;

  /// Whether the file holds the first decoder layer's norm, the tensor
  /// llama.cpp probes to tell a full model from an MTP-only file.
  final bool hasFirstTrunkLayer;

  /// A file that declares MTP layers but has no decoder trunk holds only the
  /// draft head. llama.cpp marks every trunk tensor optional for such a file,
  /// loads it without error, and then dereferences the missing weights while
  /// reserving the compute graph, killing the process with SIGSEGV.
  bool get isMtpOnly =>
      nextnPredictLayers > 0 && splitCount <= 1 && !hasFirstTrunkLayer;
}

/// Thrown for a GGUF that would crash llama.cpp instead of failing to load.
class UnsupportedGgufException extends FormatException {
  const UnsupportedGgufException(super.message);
}

const mtpOnlyGgufMessage =
    'This GGUF holds only the multi-token prediction (MTP) draft layers, not '
    'the full model, so it cannot run on its own. Download the main model '
    'file from the same repository instead.';

/// Trunk-layer probes llama.cpp uses in `nextn_flags` (most architectures use
/// `blk.0.attn_norm`; hyper-connection models use `blk.0.hc_attn_norm`).
const _trunkProbeTensors = {
  'blk.0.attn_norm.weight',
  'blk.0.hc_attn_norm.weight',
};

/// Rejects a GGUF that llama.cpp would load and then crash on.
///
/// Unreadable or unusual headers are allowed through so llama.cpp reports its
/// own load error; this check only blocks files known to crash the process.
Future<void> ensureGgufIsRunnable(File file) async {
  final summary = await inspectGgufHeader(file);
  if (summary != null && summary.isMtpOnly) {
    throw const UnsupportedGgufException(mtpOnlyGgufMessage);
  }
}

/// Reads the GGUF key-value metadata and tensor names without loading any
/// weights. Returns null when the header cannot be parsed.
Future<GgufHeaderSummary?> inspectGgufHeader(File file) async {
  RandomAccessFile? raf;
  try {
    raf = await file.open();
    final reader = _GgufReader(raf, await raf.length());
    return await reader.readSummary();
  } on Object {
    return null;
  } finally {
    await raf?.close();
  }
}

class _GgufReader {
  _GgufReader(this._raf, this._length);

  static const _chunkSize = 256 * 1024;
  // Guards against corrupt headers claiming absurd counts or lengths.
  static const _maxStringBytes = 64 * 1024 * 1024;
  static const _maxCount = 1 << 32;

  static const _typeUint8 = 0;
  static const _typeInt8 = 1;
  static const _typeUint16 = 2;
  static const _typeInt16 = 3;
  static const _typeUint32 = 4;
  static const _typeInt32 = 5;
  static const _typeFloat32 = 6;
  static const _typeBool = 7;
  static const _typeString = 8;
  static const _typeArray = 9;
  static const _typeUint64 = 10;
  static const _typeInt64 = 11;
  static const _typeFloat64 = 12;

  final RandomAccessFile _raf;
  final int _length;
  Uint8List _buffer = Uint8List(0);
  int _bufferStart = 0;
  int _position = 0;

  Future<GgufHeaderSummary?> readSummary() async {
    final magic = await _bytes(4);
    if (ascii.decode(magic, allowInvalid: true) != 'GGUF') return null;
    final version = await _uint32();
    // Version 1 used 32-bit counts; llama.cpp no longer loads it either.
    if (version < 2) return null;
    final tensorCount = await _uint64();
    final kvCount = await _uint64();
    if (tensorCount > _maxCount || kvCount > _maxCount) return null;

    String? architecture;
    final integers = <String, int>{};
    for (var i = 0; i < kvCount; i++) {
      final key = await _string();
      final type = await _uint32();
      if (key == 'general.architecture' && type == _typeString) {
        architecture = await _string();
        continue;
      }
      final isWanted =
          key == 'split.count' || key.endsWith('.nextn_predict_layers');
      if (isWanted && _isInteger(type)) {
        integers[key] = await _integer(type);
        continue;
      }
      await _skipValue(type);
    }

    var hasFirstTrunkLayer = false;
    for (var i = 0; i < tensorCount; i++) {
      final name = await _string();
      final dims = await _uint32();
      if (dims > 8) return null;
      await _skip(dims * 8 + 4 + 8); // shape, ggml type, data offset
      if (_trunkProbeTensors.contains(name)) {
        hasFirstTrunkLayer = true;
        break;
      }
    }

    return GgufHeaderSummary(
      architecture: architecture,
      nextnPredictLayers: architecture == null
          ? 0
          : integers['$architecture.nextn_predict_layers'] ?? 0,
      splitCount: integers['split.count'] ?? 0,
      hasFirstTrunkLayer: hasFirstTrunkLayer,
    );
  }

  bool _isInteger(int type) => switch (type) {
    _typeUint8 ||
    _typeInt8 ||
    _typeUint16 ||
    _typeInt16 ||
    _typeUint32 ||
    _typeInt32 ||
    _typeUint64 ||
    _typeInt64 => true,
    _ => false,
  };

  Future<int> _integer(int type) async {
    final bytes = await _bytes(_scalarSize(type));
    final data = ByteData.sublistView(bytes);
    return switch (type) {
      _typeUint8 => data.getUint8(0),
      _typeInt8 => data.getInt8(0),
      _typeUint16 => data.getUint16(0, Endian.little),
      _typeInt16 => data.getInt16(0, Endian.little),
      _typeUint32 => data.getUint32(0, Endian.little),
      _typeInt32 => data.getInt32(0, Endian.little),
      _ => data.getInt64(0, Endian.little),
    };
  }

  int _scalarSize(int type) => switch (type) {
    _typeUint8 || _typeInt8 || _typeBool => 1,
    _typeUint16 || _typeInt16 => 2,
    _typeUint32 || _typeInt32 || _typeFloat32 => 4,
    _typeUint64 || _typeInt64 || _typeFloat64 => 8,
    _ => throw const FormatException('Unknown GGUF value type'),
  };

  Future<void> _skipValue(int type) async {
    if (type == _typeString) {
      await _skip(await _stringLength());
      return;
    }
    if (type == _typeArray) {
      final elementType = await _uint32();
      final count = await _uint64();
      if (count > _maxCount) {
        throw const FormatException('GGUF array too long');
      }
      if (elementType == _typeString) {
        for (var i = 0; i < count; i++) {
          await _skip(await _stringLength());
        }
      } else if (elementType == _typeArray) {
        for (var i = 0; i < count; i++) {
          await _skipValue(_typeArray);
        }
      } else {
        await _skip(count * _scalarSize(elementType));
      }
      return;
    }
    await _skip(_scalarSize(type));
  }

  Future<int> _uint32() async =>
      ByteData.sublistView(await _bytes(4)).getUint32(0, Endian.little);

  Future<int> _uint64() async {
    final value = ByteData.sublistView(
      await _bytes(8),
    ).getUint64(0, Endian.little);
    if (value < 0) throw const FormatException('GGUF count overflow');
    return value;
  }

  Future<int> _stringLength() async {
    final length = await _uint64();
    if (length > _maxStringBytes) {
      throw const FormatException('GGUF string too long');
    }
    return length;
  }

  Future<String> _string() async =>
      utf8.decode(await _bytes(await _stringLength()), allowMalformed: true);

  Future<void> _skip(int count) async {
    final target = _position + count;
    if (target > _length) throw const FormatException('Truncated GGUF');
    _position = target;
  }

  Future<Uint8List> _bytes(int count) async {
    if (_position + count > _length) {
      throw const FormatException('Truncated GGUF');
    }
    final offset = _position - _bufferStart;
    if (offset < 0 || offset + count > _buffer.length) {
      await _raf.setPosition(_position);
      _buffer = await _raf.read(count > _chunkSize ? count : _chunkSize);
      _bufferStart = _position;
      if (_buffer.length < count) {
        throw const FormatException('Truncated GGUF');
      }
    }
    final start = _position - _bufferStart;
    _position += count;
    return Uint8List.sublistView(_buffer, start, start + count);
  }
}
