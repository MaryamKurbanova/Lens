import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionHelper {
  EncryptionHelper._();
  static final EncryptionHelper instance = EncryptionHelper._();

  static const _keyId = 'lens_aes256_key';
  final _storage = const FlutterSecureStorage();

  Future<String> encryptString(String plainText) async {
    final key = await _resolveKey();
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  Future<String> decryptString(String cipherBlob) async {
    final parts = cipherBlob.split(':');
    if (parts.length != 2) return '';
    final key = await _resolveKey();
    final iv = encrypt.IV.fromBase64(parts[0]);
    final encrypted = encrypt.Encrypted.fromBase64(parts[1]);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    return encrypter.decrypt(encrypted, iv: iv);
  }

  Future<encrypt.Key> _resolveKey() async {
    var existing = await _storage.read(key: _keyId);
    if (existing == null) {
      final secureRandom = Random.secure();
      final raw = Uint8List.fromList(List<int>.generate(32, (_) => secureRandom.nextInt(256)));
      existing = base64Encode(raw);
      await _storage.write(key: _keyId, value: existing);
    }
    return encrypt.Key.fromBase64(existing);
  }
}
