import 'package:encrypt/encrypt.dart';

class EncryptionService {
  final key = Key.fromUtf8('12345678901234567890123456789012');
  final iv = IV.fromUtf8('1234567890123456');

  String encryptData(String text) {
    final encrypter = Encrypter(AES(key));

    final encrypted = encrypter.encrypt(text, iv: iv);

    return encrypted.base64;
  }

  String decryptData(String encryptedText) {
    final encrypter = Encrypter(AES(key));

    return encrypter.decrypt64(encryptedText, iv: iv);
  }
}