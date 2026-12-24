import 'package:flutter/services.dart';

/// 폰 갤러리(사진 › Lifecraft)에 PNG를 저장한다. 안드로이드 쪽은 `Gallery.kt`.
Future<void> saveToGallery(Uint8List png, String name) =>
    const MethodChannel('lifecraft/gallery').invokeMethod<void>('save', {'png': png, 'name': name});
