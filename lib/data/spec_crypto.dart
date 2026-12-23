import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

/// End-to-end room-scoped AES-256-GCM message encryption for SPEC_HEALTH consultations.
/// Exact wire-format parity with Android SpecCrypto.kt:
/// `SPH:v1:<base64-iv>:<base64-ciphertext-with-tag>`
class SpecCrypto {
  SpecCrypto._();

  static const String prefix = 'SPH:v1:';
  static const String _hkdfInfo = 'SPEC-HEALTH-CONSULT-AES256GCM-v1';
  static final AesGcm _aesGcm = AesGcm.with256bits();
  static final Hmac _hmac = Hmac.sha256();
  static final Map<String, SecretKey> _keyCache = {};
  static final Random _random = Random.secure();

  static Future<String> encrypt({
    required String plaintext,
    required String consultationId,
    required String patientId,
    required String doctorId,
  }) async {
    if (plaintext.trim().isEmpty ||
        consultationId.isEmpty ||
        patientId.isEmpty ||
        doctorId.isEmpty) {
      return plaintext;
    }
    try {
      final iv = Uint8List.fromList(
        List<int>.generate(12, (_) => _random.nextInt(256)),
      );
      final key = await _deriveRoomKey(consultationId, patientId, doctorId);
      final secretBox = await _aesGcm.encrypt(
        utf8.encode(plaintext),
        secretKey: key,
        nonce: iv,
      );
      final combined = Uint8List(
        secretBox.cipherText.length + secretBox.mac.bytes.length,
      )
        ..setAll(0, secretBox.cipherText)
        ..setAll(secretBox.cipherText.length, secretBox.mac.bytes);
      return '$prefix${base64Encode(iv)}:${base64Encode(combined)}';
    } catch (_) {
      return plaintext;
    }
  }

  static Future<String> decryptIfNeeded({
    required String raw,
    required String consultationId,
    required String patientId,
    required String doctorId,
  }) async {
    if (raw.trim().isEmpty || !raw.startsWith(prefix)) return raw;
    if (consultationId.isEmpty || patientId.isEmpty || doctorId.isEmpty) {
      return raw;
    }
    try {
      final payload = raw.substring(prefix.length);
      final sep = payload.indexOf(':');
      if (sep <= 0 || sep >= payload.length - 1) return raw;
      final iv = base64Decode(payload.substring(0, sep));
      final combined = base64Decode(payload.substring(sep + 1));
      if (combined.length < 16) return raw;
      final cipherText = combined.sublist(0, combined.length - 16);
      final macBytes = combined.sublist(combined.length - 16);
      final key = await _deriveRoomKey(consultationId, patientId, doctorId);
      final plainBytes = await _aesGcm.decrypt(
        SecretBox(cipherText, nonce: iv, mac: Mac(macBytes)),
        secretKey: key,
      );
      return utf8.decode(plainBytes);
    } catch (_) {
      return raw;
    }
  }

  static Future<SecretKey> _deriveRoomKey(
    String consultationId,
    String patientId,
    String doctorId,
  ) async {
    final sortedPair = [patientId, doctorId]..sort();
    final cacheKey = '$consultationId|${sortedPair[0]}|${sortedPair[1]}';
    final cached = _keyCache[cacheKey];
    if (cached != null) return cached;

    final ikm = utf8.encode(
      'spec:room:$consultationId:${sortedPair[0]}:${sortedPair[1]}',
    );
    final salt = utf8.encode('spec-salt:$consultationId');
    final info = [...utf8.encode(_hkdfInfo), 0x01];

    // HKDF-Extract: PRK = HMAC-SHA256(salt, IKM)
    final prkMac = await _hmac.calculateMac(
      ikm,
      secretKey: SecretKey(salt),
    );
    // HKDF-Expand (1 block = 32 bytes): OKM = HMAC-SHA256(PRK, info || 0x01)
    final okmMac = await _hmac.calculateMac(
      info,
      secretKey: SecretKey(prkMac.bytes),
    );
    final secretKey = SecretKey(okmMac.bytes);
    _keyCache[cacheKey] = secretKey;
    return secretKey;
  }
}
