import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class PinService {
  static const int _iterations = 100000;
  static const int _keyLength = 32;

  String generateSalt([int length = 16]) {
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
    return base64Encode(bytes);
  }

  String hashPin(String pin, String base64Salt) {
    final saltBytes = base64Decode(base64Salt);
    final pinBytes = utf8.encode(pin);
    final hmac = Hmac(sha256, pinBytes);

    final numBlocks = (_keyLength / 32).ceil();
    final output = BytesBuilder();

    for (var blockIndex = 1; blockIndex <= numBlocks; blockIndex++) {
      final blockHeader = Uint8List(4)
        ..buffer.asByteData().setUint32(0, blockIndex, Endian.big);

      var u = hmac.convert([...saltBytes, ...blockHeader]).bytes;
      final xorSum = Uint8List.fromList(u);

      for (var i = 1; i < _iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < xorSum.length; j++) {
          xorSum[j] ^= u[j];
        }
      }
      output.add(xorSum);
    }

    final derivedKey = output.toBytes().sublist(0, _keyLength);
    return derivedKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  bool verifyPin({
    required String inputPin,
    required String storedHash,
    required String storedSalt,
  }) {
    final computedHash = hashPin(inputPin, storedSalt);
    if (computedHash.length != storedHash.length) return false;

    var diff = 0;
    for (var i = 0; i < computedHash.length; i++) {
      diff |= computedHash.codeUnitAt(i) ^ storedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}