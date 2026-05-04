import 'dart:convert';
import 'dart:io';
import 'package:app_campo_mdc/services/api.dart';
import 'package:path_provider/path_provider.dart';

class UploadFotosService {
  final String baseUrl = api();

  /// onProgress: valor de 0.0 a 1.0
  /// onStatus: texto pra mostrar na UI
  Future<void> postFotos({
    Function(double progress)? onProgress,
    Function(String status)? onStatus,
  }) async {
    final url = Uri.parse('$baseUrl/post_pictures');

    final dir = await getApplicationDocumentsDirectory();

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg'))
        .toList();

    if (files.isEmpty) {
      onStatus?.call('Nenhuma foto para enviar');
      onProgress?.call(1);
      return;
    }

    int enviados = 0;
    final total = files.length;

    for (final file in files) {
      try {
        onStatus?.call('Enviando ${file.path.split('/').last}');

        final request = await HttpClient().postUrl(url);

        final fileBytes = await file.readAsBytes();
        final fileName = file.path.split(Platform.pathSeparator).last;

        final boundary =
            '----dartFormBoundary${DateTime.now().millisecondsSinceEpoch}';

        request.headers.set(
          'Content-Type',
          'multipart/form-data; boundary=$boundary',
        );

        final body = <int>[];

        body.addAll(utf8.encode('--$boundary\r\n'));
        body.addAll(
          utf8.encode(
            'Content-Disposition: form-data; name="file"; filename="$fileName"\r\n',
          ),
        );
        body.addAll(utf8.encode('Content-Type: image/jpeg\r\n\r\n'));
        body.addAll(fileBytes);
        body.addAll(utf8.encode('\r\n--$boundary--\r\n'));

        request.add(body);

        final response = await request.close();

        if (response.statusCode == 200) {
          await file.delete();
        } else {
          print('Erro ao enviar ${file.path}: ${response.statusCode}');
        }
      } catch (e) {
        print('Erro no upload: $e');
      }

      enviados++;
      onProgress?.call(enviados / total);
    }

    onStatus?.call('Upload finalizado');
    onProgress?.call(1);
  }
}
