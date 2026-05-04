import 'dart:convert';
import 'dart:io';
import 'package:app_campo_mdc/objects/beneficiamento.dart';
import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/services/api.dart';
import 'package:app_campo_mdc/services/camera_service.dart';
import 'package:app_campo_mdc/services/upload_service.dart';
import 'package:app_campo_mdc/widgets/mostrar_fotos.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class CadastroBeneficiamento extends StatefulWidget {
  const CadastroBeneficiamento({super.key});

  @override
  State<CadastroBeneficiamento> createState() => _CadastroBeneficiamentoState();
}

class _CadastroBeneficiamentoState extends State<CadastroBeneficiamento> {
  List<Beneficiamento> linhas = [];

  void adicionarLinha() {
    setState(() {
      linhas.add(Beneficiamento(data: DateTime.now(), fotos: []));
    });
  }

  void removerLinha(int index) {
    setState(() {
      linhas.removeAt(index);
    });
  }

  final cameraService = CameraService.instance;
  final uploadService = UploadFotosService();

  Future<void> _postTudo(List<Beneficiamento> linhas) async {
    final url = Uri.parse('${api()}/post_beneficiamento');
    final body = linhas.map((l) => l.toJson()).toList();

    try {
      final response = await post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados Enviados com Sucesso!')),
        );
        setState(() {
          linhas.clear();
          linhas.add(Beneficiamento(data: DateTime.now(), fotos: []));
        });
      } else {
        throw Exception("Erro ${response.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro ao enviar $e")));
    }
  }

  @override
  void initState() {
    super.initState();
    linhas.add(Beneficiamento(data: DateTime.now(), fotos: []));
  }

  //turnos
  List<String> turnos = ['Diurno', 'Noturno'];

  //materiais
  List<String> materiais = [
    'Filão',
    'Material de 1ª',
    'Material de 2ª',
    'Pé de Rampa',
  ];
  String? _materialSelecionado;

  //linhas
  List<String> numeroLinhas = ['Linha 01', 'Linha 02', 'Linha H3'];

  //Quantidade

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: Text("Beneficiamento", style: theme.textTheme.titleLarge),
        iconTheme: theme.iconTheme,
      ),
      persistentFooterAlignment: AlignmentDirectional.bottomCenter,
      persistentFooterButtons: [
        FloatingActionButton(
          onPressed: () async {
            _postTudo(linhas);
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
        SizedBox(width: 100),
        FloatingActionButton(
          onPressed: adicionarLinha,
          child: const Icon(Icons.add),
        ),
      ],
      body: ListView.builder(
        padding: const EdgeInsetsGeometry.all(12),
        itemCount: linhas.length,
        itemBuilder: (context, index) {
          final Beneficiamento l = linhas[index];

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
                        "Cadastro ${index + 1}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => removerLinha(index),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Linha'),
                      hint: Text('Linha'),
                      onChanged: (e) {
                        l.planta = e ?? '';
                      },
                      items: numeroLinhas
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Turno'),
                      hint: Text('Turno'),
                      onChanged: (e) {
                        l.turno = e ?? '';
                      },
                      items: turnos
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: DropdownButtonFormField(
                            decoration: standardDecoration('Material'),
                            hint: Text('Material'),
                            onChanged: (e) {
                              l.origem = e ?? '';
                              setState(() {
                                _materialSelecionado = e;
                              });
                            },
                            items: materiais
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _materialSelecionado == 'Filão' ? 88 : 0,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 8.0,
                            bottom: 8,
                            left: 8,
                          ),
                          child: Visibility(
                            visible: _materialSelecionado == 'Filão',
                            child: TextFormField(
                              decoration: standardDecoration('N'),
                              keyboardType: TextInputType.number,
                              onChanged: (e) {
                                l.origemN = e;
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: TextFormField(
                      decoration: standardDecoration('Quantidade de Conchas'),
                      keyboardType: TextInputType.number,
                      onChanged: (e) {
                        l.conchas = int.tryParse(e) ?? 0;
                      },
                    ),
                  ),
                  MostrarFotos(fotos: l.fotos, theme: theme),
                  Padding(
                    padding: const EdgeInsets.all(8),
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
                              l.fotos.add(foto.path);
                            });
                          }
                        } else if (result == 'galeria') {
                          final images = await cameraService
                              .escolherDaGaleria();
                          if (images.isNotEmpty) {
                            setState(() {
                              l.fotos.addAll(images.map((e) => e.path));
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
