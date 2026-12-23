import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class EncodedAttachment {
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String base64Data;

  const EncodedAttachment({
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.base64Data,
  });
}

class RecordedVoiceNote {
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String base64Data;
  final int durationSec;

  const RecordedVoiceNote({
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.base64Data,
    required this.durationSec,
  });
}

class MediaAttachmentHelper {
  MediaAttachmentHelper._();

  static const int maxBinaryBytes = 520 * 1024;
  static final ImagePicker _imagePicker = ImagePicker();

  static Uint8List? decodeBase64Bytes(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final clean = raw.contains('base64,') ? raw.split('base64,').last : raw;
      return base64Decode(clean.trim());
    } catch (_) {
      return null;
    }
  }

  static Future<String?> pickAndEncodeAvatar() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 320,
      maxHeight: 320,
      imageQuality: 72,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    if (bytes.length > maxBinaryBytes) {
      throw Exception('Image is too large. Please pick a smaller photo.');
    }
    return base64Encode(bytes);
  }

  static Future<EncodedAttachment?> pickDocumentBase64() async {
    final file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBinaryBytes) {
      throw Exception(
        'File exceeds 520 KB inline limit. Choose a smaller or compressed file.',
      );
    }
    final safeName = file.name.isNotEmpty ? file.name : 'document';
    return EncodedAttachment(
      fileName: safeName.length > 240 ? safeName.substring(0, 240) : safeName,
      mimeType: _guessMimeType(safeName),
      sizeBytes: bytes.length,
      base64Data: base64Encode(bytes),
    );
  }

  static Future<void> openAttachmentInViewer({
    required String fileName,
    required String mimeType,
    required String base64Data,
  }) async {
    final bytes = decodeBase64Bytes(base64Data);
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Attachment data is corrupted or empty.');
    }
    final cacheDir = await getTemporaryDirectory();
    final dir = Directory('${cacheDir.path}/attachments');
    if (!await dir.exists()) await dir.create(recursive: true);
    final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final file = File('${dir.path}/${sanitized.isEmpty ? "file.bin" : sanitized}');
    await file.writeAsBytes(bytes, flush: true);
    final res = await OpenFilex.open(file.path);
    if (res.type != ResultType.done) {
      throw Exception(res.message.isNotEmpty ? res.message : 'No viewer app available.');
    }
  }

  static String _guessMimeType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.doc')) return 'application/msword';
    if (lower.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (lower.endsWith('.txt')) return 'text/plain';
    if (lower.endsWith('.m4a')) return 'audio/mp4';
    return 'application/octet-stream';
  }
}

class VoiceNoteRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  String? _outputPath;
  int _startedAtMs = 0;

  Future<void> start() async {
    final ok = await _recorder.hasPermission();
    if (!ok) {
      throw Exception('Microphone permission required for voice notes.');
    }
    final cacheDir = await getTemporaryDirectory();
    final dir = Directory('${cacheDir.path}/voice');
    if (!await dir.exists()) await dir.create(recursive: true);
    _outputPath = '${dir.path}/vn_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _startedAtMs = DateTime.now().millisecondsSinceEpoch;
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 24000,
        sampleRate: 16000,
      ),
      path: _outputPath!,
    );
  }

  Future<RecordedVoiceNote> stopAndEncode() async {
    final path = await _recorder.stop() ?? _outputPath;
    if (path == null) {
      throw Exception('No active voice recording.');
    }
    final durationSec =
        ((DateTime.now().millisecondsSinceEpoch - _startedAtMs) ~/ 1000)
            .clamp(1, 3600);
    final file = File(path);
    if (!await file.exists()) {
      throw Exception('Recorded audio file not found.');
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > MediaAttachmentHelper.maxBinaryBytes) {
      throw Exception(
        'Voice note is too long. Please keep voice notes under ~2 minutes.',
      );
    }
    try {
      await file.delete();
    } catch (_) {}
    _outputPath = null;
    return RecordedVoiceNote(
      fileName: 'voice_note_${DateTime.now().millisecondsSinceEpoch}.m4a',
      mimeType: 'audio/mp4',
      sizeBytes: bytes.length,
      base64Data: base64Encode(bytes),
      durationSec: durationSec,
    );
  }

  Future<void> cancel() async {
    try {
      if (await _recorder.isRecording()) {
        await _recorder.cancel();
      }
    } catch (_) {}
    final p = _outputPath;
    if (p != null) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    _outputPath = null;
  }

  void dispose() {
    _recorder.dispose();
  }
}

class VoiceNotePlayer {
  final AudioPlayer _player = AudioPlayer();
  String? _playingId;

  Future<void> toggle(
    String id,
    String base64Data,
    void Function(String? playingId) onStateChanged,
  ) async {
    if (_playingId == id) {
      await stop(onStateChanged: onStateChanged);
      return;
    }
    await stop();
    try {
      final bytes = MediaAttachmentHelper.decodeBase64Bytes(base64Data);
      if (bytes == null || bytes.isEmpty) {
        onStateChanged(null);
        return;
      }
      final cacheDir = await getTemporaryDirectory();
      final dir = Directory('${cacheDir.path}/voice');
      if (!await dir.exists()) await dir.create(recursive: true);
      final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final file = File('${dir.path}/play_$safeId.m4a');
      await file.writeAsBytes(bytes, flush: true);

      _playingId = id;
      onStateChanged(id);
      _player.onPlayerComplete.first.then((_) {
        if (_playingId == id) {
          _playingId = null;
          onStateChanged(null);
        }
      });
      await _player.play(DeviceFileSource(file.path));
    } catch (_) {
      _playingId = null;
      onStateChanged(null);
    }
  }

  Future<void> stop({void Function(String? playingId)? onStateChanged}) async {
    try {
      await _player.stop();
    } catch (_) {}
    _playingId = null;
    onStateChanged?.call(null);
  }

  void dispose() {
    _player.dispose();
  }
}
