import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class SecurityService {
  static const _storage = FlutterSecureStorage();
  static const _keyKey = 'encryptionKey';
  static const _macKey = 'macKey';

  static Future<String> _getOrCreateKey(String keyName) async {
    var key = await _storage.read(key: keyName);
    if (key == null) {
      key = encrypt.Key.fromSecureRandom(32).base64;
      await _storage.write(key: keyName, value: key);
    }
    return key;
  }

  static Future<String> encryptData(String plainText) async {
    final key = await _getOrCreateKey(_keyKey);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromBase64(key)),
    );
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    final mac = await generateMAC(encrypted.base64);
    return '${encrypted.base64}:${iv.base64}:$mac';
  }

  static Future<String> decryptData(String encryptedData) async {
    final parts = encryptedData.split(':');
    if (parts.length != 3) {
      throw Exception('Invalid encrypted data');
    }
    final encrypted = parts[0];
    final iv = parts[1];
    final mac = parts[2];
    if (!(await verifyMAC(encrypted, mac))) {
      throw Exception('MAC verification failed');
    }
    final key = await _getOrCreateKey(_keyKey);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromBase64(key)),
    );
    return encrypter.decrypt(
      encrypt.Encrypted.fromBase64(encrypted),
      iv: encrypt.IV.fromBase64(iv),
    );
  }

  static Future<String> generateMAC(String data) async {
    final key = await _getOrCreateKey(_macKey);
    final hmac = Hmac(sha256, utf8.encode(key));
    return hmac.convert(utf8.encode(data)).toString();
  }

  static Future<bool> verifyMAC(String data, String mac) async {
    final calculatedMac = await generateMAC(data);
    return calculatedMac == mac;
  }

  static Future<Map<String, dynamic>> encryptMap(
    Map<String, dynamic> data,
  ) async {
    Map<String, dynamic> encryptedData = {};
    for (var entry in data.entries) {
      if (entry.value is String) {
        encryptedData[entry.key] = await encryptData(entry.value);
      } else {
        encryptedData[entry.key] = entry.value;
      }
    }
    return encryptedData;
  }

  static Future<Map<String, dynamic>> decryptMap(
    Map<String, dynamic> data,
  ) async {
    Map<String, dynamic> decryptedData = {};
    for (var entry in data.entries) {
      if (entry.value is String) {
        decryptedData[entry.key] = await decryptData(entry.value);
      } else {
        decryptedData[entry.key] = entry.value;
      }
    }
    return decryptedData;
  }
}
