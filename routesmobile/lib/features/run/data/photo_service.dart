import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Foto do comprovante (RF-43): câmera do sistema → WebP de ~200 KB guardado no celular
/// até subir (doc §18: "comprimidas para WebP"). Depois de enviada, o arquivo é apagado.
class PhotoService {
  final _picker = ImagePicker();

  /// Abre a câmera. Devolve o caminho da foto pronta, ou null se o motorista desistir.
  Future<String?> take() async {
    final shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      maxHeight: 1600,
      requestFullMetadata: false, // sem localização/EXIF do aparelho
    );
    if (shot == null) return null;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/proofs');
    await dir.create(recursive: true);
    final name = const Uuid().v4();
    try {
      final webp = await FlutterImageCompress.compressAndGetFile(
        shot.path,
        '${dir.path}/$name.webp',
        format: CompressFormat.webp,
        quality: 70,
        minWidth: 1280,
        minHeight: 1280,
      );
      if (webp != null) return webp.path;
      // Aparelho sem WebP: JPEG, também reduzido
      final jpg = await FlutterImageCompress.compressAndGetFile(
        shot.path,
        '${dir.path}/$name.jpg',
        quality: 70,
        minWidth: 1280,
        minHeight: 1280,
      );
      return jpg?.path;
    } finally {
      await discard(shot.path);
    }
  }

  Future<void> discard(String? path) async {
    if (path == null) return;
    try {
      await File(path).delete();
    } catch (_) {
      // já não existe
    }
  }
}

final photoServiceProvider = Provider<PhotoService>((ref) => PhotoService());
