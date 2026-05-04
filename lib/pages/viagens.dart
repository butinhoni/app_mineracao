import 'dart:convert';
import 'package:app_campo_mdc/services/camera_service.dart';
import 'package:app_campo_mdc/services/upload_service.dart';
import 'package:app_campo_mdc/widgets/mostrar_fotos.dart';
import 'package:http/http.dart';
import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/services/api.dart';
import 'package:app_campo_mdc/services/formatter.dart';
import 'package:flutter/material.dart';
import 'package:app_campo_mdc/objects/viagens.dart';
import 'dart:io';

class CadastroViagensPage extends StatefulWidget {
  const CadastroViagensPage({super.key});

  @override
  State<CadastroViagensPage> createState() => _CadastroViagensPageState();
}

class _CadastroViagensPageState extends State<CadastroViagensPage> {
  List<Viagem> viagens = [];

  void adicionarViagem() {
    setState(() {
      viagens.add(Viagem(data: DateTime.now(), fotos: []));
    });
  }

  void removerViagem(int index) {
    setState(() {
      viagens.removeAt(index);
    });
  }

  final cameraService = CameraService.instance;
  final uploadService = UploadFotosService();

  Future<void> _postTudo(List<Viagem> viagens) async {
    final url = Uri.parse("${api()}/post_viagens");

    final body = viagens.map((e) => e.toJson()).toList();

    try {
      final response = await post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Dados Enviados com Sucesso!!')));
        setState(() {
          viagens.clear();
          viagens.add(Viagem(data: DateTime.now(), fotos: []));
        });
      } else {
        throw Exception('Erro ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao enviar $e')));
    }
  }

  bool validarHorimetro(Viagem v) {
    return v.hFim > v.hIni;
  }

  List<String> caminhoes = [
    'FE-01',
    'FE-02',
    'FE-03',
    'FE-04',
    'FE-05',
    'FE-06',
  ]; //ajustar essa porra depois, pegar do banco de dados, criar tela de cadastro etc.
  String? caminhaoSelecionado;

  List<String> tiposViagem = ['Bota-fora', 'Planta'];
  String? tipoViagemSelecionado;

  @override
  void initState() {
    super.initState();
    viagens.add(Viagem(data: DateTime.now(), fotos: []));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Carregamentos", style: theme.textTheme.titleLarge),
        backgroundColor: theme.primaryColor,
        iconTheme: theme.iconTheme,
      ),
      persistentFooterAlignment: AlignmentDirectional.bottomCenter,
      persistentFooterButtons: [
        FloatingActionButton(
          onPressed: adicionarViagem,
          child: const Icon(Icons.add),
        ),
        SizedBox(width: 100),
        FloatingActionButton(
          onPressed: () async {
            _postTudo(viagens);
            double progresso = 0;
            String status = 'Iniciando...';
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) {
                return StatefulBuilder(
                  builder: (context, setStateDialog) {
                    return AlertDialog(
                      title: const Text('Enviando Fotos'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LinearProgressIndicator(value: progresso),
                          const SizedBox(height: 16),
                          const Text('Enviando fotos'),
                        ],
                      ),
                    );
                  },
                );
              },
            );

            final service = UploadFotosService();

            await service.postFotos(
              onProgress: (p) {
                progresso = p;
                (context as Element).markNeedsBuild();
              },

              onStatus: (s) {
                status = s;
                (context as Element).markNeedsBuild();
              },
            );

            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Fotos Enviadas")));
            }
          },
          child: const Icon(Icons.save),
        ),
      ],
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: viagens.length,
        itemBuilder: (context, index) {
          final v = viagens[index];
          final erroHorimetro = !validarHorimetro(v);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: theme.colorScheme.surfaceTint,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Viagem ${index + 1}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => removerViagem(index),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Caminhão'),
                      hint: Text('Caminhão'),
                      onChanged: (e) {
                        v.caminhao = e ?? '';
                      },
                      items: caminhoes
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration("Tipo de Viagem"),
                      hint: Text('Tipo de Viagem'),
                      onChanged: (e) {
                        v.tipo = e ?? '';
                      },
                      items: tiposViagem
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: TextField(
                      decoration: standardDecoration('Quantidade de Viagens'),
                      keyboardType: TextInputType.number,
                      onChanged: (val) => v.quantidade = int.tryParse(val) ?? 0,
                    ),
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: TextField(
                            decoration: standardDecoration(
                              "Hora Inicial",
                            ).copyWith(),
                            keyboardType: TextInputType.number,
                            inputFormatters: [HoraInputFormatter()],
                            onChanged: (val) => v.horaInicio = val,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          decoration: standardDecoration('Hora Final'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [HoraInputFormatter()],
                          onChanged: (val) => v.horaFim = val,
                        ),
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: standardDecoration('Horimetro Inicial'),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            v.hIni = double.tryParse(val) ?? 0;
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          decoration: standardDecoration('Horimetro Final')
                              .copyWith(
                                errorText: erroHorimetro
                                    ? "Final deve ser maior que inicial"
                                    : null,
                              ),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            v.hFim = double.tryParse(val) ?? 0;
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    decoration: const InputDecoration(labelText: "Obs"),
                    onChanged: (val) => v.obs = val,
                  ),
                  MostrarFotos(fotos: v.fotos, theme: theme),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: FilledButton(
                      onPressed: () async {
                        final result = await showModalBottomSheet(
                          context: context,
                          builder: (_) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Icon(Icons.camera),
                                title: Text('Tirar Foto'),
                                onTap: () => Navigator.pop(context, 'camera'),
                              ),
                              ListTile(
                                leading: Icon(Icons.photo),
                                title: Text('Escolher da Galeria'),
                                onTap: () => Navigator.pop(context, 'galeria'),
                              ),
                            ],
                          ),
                        );

                        if (result == 'camera') {
                          final foto = await cameraService.tirarFoto();
                          if (foto != null) {
                            setState(() {
                              v.fotos.add(foto.path);
                            });
                          }
                        } else if (result == 'galeria') {
                          final images = await cameraService
                              .escolherDaGaleria();
                          if (images.isNotEmpty) {
                            setState(() {
                              v.fotos.addAll(images.map((e) => e.path));
                            });
                          }
                        }
                      },
                      child: botaoFoto(theme),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
