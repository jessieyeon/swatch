// 사진첩에서 사진 고르기 (M1-1) — image_picker는 여기서만 쓴다. 테스트는 가짜 PhotoSource로 바꿔 끼운다.
// json-server는 파일을 받지 못하므로, 사진을 줄여(가로 1280 · 품질 75) data URL(base64)로 바꿔 imageUrl에 넣는다.
import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class PickedPhoto {
  const PickedPhoto({required this.dataUrl, required this.name});

  /// data:image/jpeg;base64,… — RefImage가 그대로 그린다
  final String dataUrl;
  final String name;
}

abstract class PhotoSource {
  /// 사용자가 취소하면 null
  Future<PickedPhoto?> pickFromGallery();
}

class GalleryPhotoSource implements PhotoSource {
  final _picker = ImagePicker();

  @override
  Future<PickedPhoto?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280, // db.json이 너무 커지지 않게 줄인다
      imageQuality: 75,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = file.name.toLowerCase();
    final mime = file.mimeType ??
        (name.endsWith('.png')
            ? 'image/png'
            : name.endsWith('.webp')
                ? 'image/webp'
                : name.endsWith('.gif')
                    ? 'image/gif'
                    : 'image/jpeg');
    return PickedPhoto(dataUrl: 'data:$mime;base64,${base64Encode(bytes)}', name: file.name);
  }
}
