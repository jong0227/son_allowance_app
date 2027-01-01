import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../practice.dart';
import '../services/photo_store.dart';
import 'settings_provider.dart';
import 'sync_provider.dart';

final photoStoreProvider = Provider<PhotoStore>((ref) => PhotoStore(
      folder: () async => Directory(p.join((await getApplicationSupportDirectory()).path, 'photos')),
      cloud: () => ref.read(settingsProvider).familyCode == null
          ? null
          : ref.read(familySyncServiceProvider),
      readOnly: ref.watch(practiceProvider) != null,
    ));

/// 사진 한 장. 아직 다른 폰에서 안 올라왔으면 null.
final photoProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, key) => ref.watch(photoStoreProvider).get(key));
