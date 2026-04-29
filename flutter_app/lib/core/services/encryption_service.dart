import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'encryption_service.g.dart';

/// Client-side AES-256-GCM encryption for message content.
/// Keys are derived per-conversation and stored in secure storage.
@riverpod
EncryptionService encryptionService(EncryptionServiceRef ref) {
  return EncryptionService();
}

class EncryptionService {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  /// Derive a conversation key from both user IDs (deterministic, shared)
  String _conversationKeyId(String convId) => 'conv_key_$convId';

  /// Get or create an encryption key for a conversation
  Future<Uint8List> _getConversationKey(String conversationId) async {
    final keyId = _conversationKeyId(conversationId);
    final stored = await _storage.read(key: keyId);

    if (stored != null) {
      return base64Decode(stored);
    }

    // Generate a new 256-bit key
    final key = _generateKey();
    await _storage.write(key: keyId, value: base64Encode(key));
    return key;
  }

  Uint8List _generateKey() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)));
  }

  /// Encrypt a message for storage
  Future<EncryptedMessage> encrypt(String conversationId, String plaintext) async {
    final key = await _getConversationKey(conversationId);
    final iv = _generateIv();

    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), 128, iv, Uint8List(0)),
      );

    final input = Uint8List.fromList(utf8.encode(plaintext));
    final output = Uint8List(cipher.getOutputSize(input.length));
    var offset = 0;
    offset += cipher.processBytes(input, 0, input.length, output, offset);
    cipher.doFinal(output, offset);

    return EncryptedMessage(
      encrypted: base64Encode(output),
      iv: base64Encode(iv),
    );
  }

  /// Decrypt a stored message
  Future<String> decrypt(
    String conversationId,
    String encryptedBase64,
    String ivBase64,
  ) async {
    try {
      final key = await _getConversationKey(conversationId);
      final iv = base64Decode(ivBase64);
      final encrypted = base64Decode(encryptedBase64);

      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(KeyParameter(key), 128, iv, Uint8List(0)),
        );

      final output = Uint8List(cipher.getOutputSize(encrypted.length));
      var offset = 0;
      offset += cipher.processBytes(encrypted, 0, encrypted.length, output, offset);
      cipher.doFinal(output, offset);

      return utf8.decode(output.sublist(0, output.length));
    } catch (e) {
      return '[encrypted message]';
    }
  }

  Uint8List _generateIv() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(12, (_) => random.nextInt(256)));
  }

  /// Store a shared conversation key (received from the other party via secure channel)
  Future<void> storeConversationKey(String conversationId, String keyBase64) async {
    await _storage.write(
      key: _conversationKeyId(conversationId),
      value: keyBase64,
    );
  }

  Future<void> deleteConversationKey(String conversationId) async {
    await _storage.delete(key: _conversationKeyId(conversationId));
  }
}

class EncryptedMessage {
  final String encrypted;
  final String iv;

  const EncryptedMessage({required this.encrypted, required this.iv});
}
