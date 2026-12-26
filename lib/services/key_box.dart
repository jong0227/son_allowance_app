import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart';

/// 부모 폰의 AI 인증키를 아이 폰에 건네는 잠금 상자(X25519 + AES-GCM).
///
/// 가족 동기화 문서는 가족 코드를 아는 사람이면 읽을 수 있으므로 인증키를 그대로 올리지 않는다.
/// 1. 아이 폰이 자물쇠(공개키)를 만들어 올린다. 여는 열쇠(비밀키)는 아이 폰 파일에만 있다.
/// 2. 부모가 두 폰의 [code]가 같은지 보고 누르면, 부모 폰이 인증키를 그 자물쇠로 잠가 올린다.
/// 3. 아이 폰만 풀 수 있다. 숫자를 견주는 것은 남이 끼워 넣은 자물쇠를 알아보기 위해서다.
class KeyBox {
  KeyBox._();
  static final _x = X25519();
  static final _aes = AesGcm.with256bits();
  static const _use = 'lifecraft-ai-key-v1';

  /// 새 자물쇠: (여는 열쇠, 자물쇠)
  static Future<(String secret, String lock)> create() async {
    final pair = await _x.newKeyPair();
    return (
      base64Encode(await pair.extractPrivateKeyBytes()),
      base64Encode((await pair.extractPublicKey()).bytes),
    );
  }

  static Future<String> lockOf(String secret) async {
    final pair = await _x.newKeyPairFromSeed(base64Decode(secret));
    return base64Encode((await pair.extractPublicKey()).bytes);
  }

  static final _codes = <String, String>{};

  /// 두 폰에서 견주는 숫자 여덟 자리. 같은 숫자가 나오는 가짜를 찾기 어렵게 일부러 여러 번 섞는다.
  static String code(String lock) => _codes.putIfAbsent(lock, () {
    var h = c.sha256.convert(utf8.encode('$_use$lock')).bytes;
    for (var i = 0; i < 10000; i++) {
      h = c.sha256.convert(h).bytes;
    }
    final n = h.take(6).fold(0, (a, b) => a * 256 + b) % 100000000;
    final s = n.toString().padLeft(8, '0');
    return '${s.substring(0, 4)} ${s.substring(4)}';
  });

  static Future<SecretKey> _shared(KeyPair mine, String other, String lock) async {
    final secret = await _x.sharedSecretKey(
      keyPair: mine,
      remotePublicKey: SimplePublicKey(base64Decode(other), type: KeyPairType.x25519),
    );
    return Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 32,
    ).deriveKey(secretKey: secret, nonce: utf8.encode(lock), info: utf8.encode(_use));
  }

  /// [text]를 [lock]으로 잠근다.
  static Future<String> seal(String text, String lock) async {
    final pair = await _x.newKeyPair();
    final from = base64Encode((await pair.extractPublicKey()).bytes);
    // 글자 수로 내용을 짐작하지 못하게 길이를 맞춘다.
    final padded = text.padRight(max(text.length, 256));
    final box = await _aes.encrypt(
      utf8.encode(padded),
      secretKey: await _shared(pair, lock, lock),
    );
    return jsonEncode({'to': lock, 'from': from, 'box': base64Encode(box.concatenation())});
  }

  /// 잠긴 글이 어느 자물쇠에게 온 것인지
  static String? sealedFor(String sealed) {
    try {
      return (jsonDecode(sealed) as Map)['to'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// 풀지 못하면(다른 자물쇠, 고쳐진 글) null
  static Future<String?> open(String sealed, String secret) async {
    try {
      final data = jsonDecode(sealed) as Map;
      final pair = await _x.newKeyPairFromSeed(base64Decode(secret));
      final lock = base64Encode((await pair.extractPublicKey()).bytes);
      final box = SecretBox.fromConcatenation(
        base64Decode(data['box'] as String),
        nonceLength: _aes.nonceLength,
        macLength: _aes.macAlgorithm.macLength,
      );
      final text = await _aes.decrypt(
        box,
        secretKey: await _shared(pair, data['from'] as String, lock),
      );
      return utf8.decode(text).trimRight();
    } catch (_) {
      return null;
    }
  }
}
