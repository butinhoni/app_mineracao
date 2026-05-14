import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class CameraService {
  static final CameraService instance = CameraService._constructor();
  final ImagePicker _picker = ImagePicker();

  CameraService._constructor();

  /// Função interna pra salvar a imagem no diretório do app
  Future<File> _salvarImagem(XFile pickedFile) async {
    final Directory fotosDir = await getApplicationDocumentsDirectory();

    final String fileName = path.basename(pickedFile.path);
    final String newPath = path.join(fotosDir.path, fileName);

    final File savedImage = await File(pickedFile.path).copy(newPath);

    return savedImage;
  }

  /// 📷 Tirar foto com a câmera
  Future<File?> tirarFoto() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70, // já reduz tamanho (ajuda MUITO no campo)
    );

    if (pickedFile != null) {
      return await _salvarImagem(pickedFile);
    }

    return null;
  }

  /// 🖼️ Selecionar da galeria
  Future<List<File>> escolherDaGaleria() async {
    final pickedFiles = await _picker.pickMultiImage(imageQuality: 70);
    if (pickedFiles.isEmpty) return [];

    final List<File> imagensSalvas = [];

    for (final file in pickedFiles) {
      final saved = await _salvarImagem(file);
      imagensSalvas.add(saved);
    }

    return imagensSalvas;
  }

  Future<File?> escolherUmaFoto() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      return await _salvarImagem(pickedFile);
    }
    return null;
  }
}
