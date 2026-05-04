import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
  
  
  //função pra tirar fotos
  class CameraService {
    static final CameraService instance = CameraService._constructor();

    CameraService._constructor();

    Future<File?> tirarFoto() async {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(
          source: ImageSource.camera,
        );

        if (pickedFile != null) {

        //achar o armazenamento
        final Directory fotosDir = await getApplicationDocumentsDirectory();
      // final Directory fotosDir = Directory("/storage/emulated/0/DCIM/Camera/"); //aqui usei o endereço fixo da camera


        //nome do arquivo da foto
        final String fileName = path.basename(pickedFile.path);
        
        //caminho pra salvar
        final String newPath = path.join(fotosDir.path, fileName);

        //joga a imagem lá
        final File savedImage = await File(pickedFile.path).copy(newPath);

        return savedImage;

        } else {
          return null; // Retorna null se nenhuma imagem foi selecionada
        }
      }
    
  }
  