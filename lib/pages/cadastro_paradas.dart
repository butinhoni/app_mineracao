import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/objects/paradas.dart';
import 'package:app_campo_mdc/services/camera_service.dart';
import 'package:app_campo_mdc/services/formatter.dart';
import 'package:app_campo_mdc/services/api.dart';
import 'package:app_campo_mdc/services/upload_service.dart';
import 'package:app_campo_mdc/widgets/mostrar_fotos.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'dart:convert';

class CadastroParadas extends StatefulWidget {
  const CadastroParadas({super.key});

  @override
  State<CadastroParadas> createState() => _CadastroParadasState();
}

class _CadastroParadasState extends State<CadastroParadas> {
  List<Parada> paradas = [];

  void _addParada() {
    setState(() {
      paradas.add(Parada(data: DateTime.now(), fotos: []));
    });
  }

  void _rmvParada(int index) {
    setState(() {
      paradas.removeAt(index);
    });
  }

  void _postTudo(List<Parada> paradas) async {
    final url = Uri.parse('${api()}/post_paradas');
    final body = paradas.map((p) => p.toJson()).toList();

    try {
      final response = await post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('enviado com sucesso')));

        setState(() {
          paradas.clear();
          paradas.add(Parada(data: DateTime.now(), fotos: []));
        });
      } else {
        throw Exception("Erro ${response.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('erro ao enviar $e')));
    }
  }

  final uploadFotos = UploadFotosService();

  //linhas
  final List<String> numeroLinhas = ['Linha 01', 'Linha 02', 'Linha H3'];

  //motivos
  //
  static const manutencao = [
    'Troca de Martelo',
    'Troca de Rolamento',
    'Troca de Grelha',
    'Troca de Correia',
    'Troca de Revestimento',
    'Troca de Bomba',
    'Outro',
  ];

  static const falhas = [
    'Falha Mecânica',
    'Falha Elétrica',
    'Falha Hidráulica',
    'Falha Eletrônica',
    'Superaquecimento',
    'Outro',
  ];

  static const operacao = [
    'Obstrução de Moinho',
    'Obstrução de Britador',
    'Material Indevido (Ferro)',
    'Excesso de Material',
    'Ajuste Operacional',
    'Outro',
  ];

  static const externos = [
    'Chuva',
    'Falta de Material',
    'Transbordamento',
    'Outro',
  ];

  static const infraestrutura = [
    'Falta de Energia',
    'Oscilação de Energia',
    'Falta de Água',
    'Vazamento',
    'Falta de Colaborador',
    'Sem Turno',
    'Parada Operacional',
    'Outro',
  ];
  final Map<String, List<String>> motivosParada = {
    'Manutenção': manutencao,
    'Falhas': falhas,
    'Operação': operacao,
    'Fatores Externos': externos,
    'Infraestrutura': infraestrutura,
  };

  static const List<String> equipamentos = [
    'Moinho',
    'Bomba de Captação',
    'Bomba de Rejeitos',
  ];

  String? categoriaSelecionada;
  String? motivoSelecionado;
  List<String> _motivos = [];
  //horas
  final List<String> _turnos = ['Diurno', 'Noturno'];

  @override
  void initState() {
    super.initState();
    paradas.add(Parada(data: DateTime.now(), fotos: []));
  }

  @override
  Widget build(BuildContext context) {
    final CameraService cameraService = CameraService.instance;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: Text('Paradas', style: theme.textTheme.titleLarge),
        iconTheme: theme.iconTheme,
      ),
      persistentFooterAlignment: AlignmentDirectional.bottomCenter,
      persistentFooterButtons: [
        FloatingActionButton(
          onPressed: _addParada,
          child: const Icon(Icons.add),
        ),
        SizedBox(width: 100),
        FloatingActionButton(
          onPressed: () {
            _postTudo(paradas);
            uploadFotos.postFotos();
          },
          child: const Icon(Icons.save),
        ),
      ],
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: paradas.length,
        itemBuilder: (context, index) {
          final Parada p = paradas[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: theme.colorScheme.surfaceTint,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Parada ${index + 1}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _rmvParada(index),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Linha'),
                      hint: Text('Linha'),
                      onChanged: (e) {
                        p.planta = e ?? "?";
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
                      decoration: standardDecoration('Equipamento'),
                      hint: Text('Equipamento'),
                      onChanged: (e) {
                        p.equipamento = e ?? "?";
                      },
                      items: equipamentos
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Tipo'),
                      initialValue: categoriaSelecionada,
                      hint: Text('Tipo'),
                      onChanged: (e) {
                        p.tipo = e ?? '?';
                        setState(() {
                          categoriaSelecionada = e;
                          _motivos = motivosParada[e] ?? [];
                          motivoSelecionado = null;
                        });
                      },
                      items: motivosParada.keys
                          .toList()
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: DropdownButtonFormField(
                      decoration: standardDecoration('Motivo'),
                      initialValue: motivoSelecionado,
                      hint: Text('Motivo'),
                      onChanged: (e) {
                        p.motivo = e ?? '?';
                        setState(() {
                          motivoSelecionado = e;
                        });
                      },
                      items:
                          (categoriaSelecionada != null ? _motivos : <String>[])
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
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
                        p.turno = e ?? "?";
                      },
                      items: _turnos
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: TextFormField(
                              decoration: standardDecoration('Hora Inicio'),
                              keyboardType: TextInputType.number,
                              inputFormatters: [HoraInputFormatter()],
                              onChanged: (e) {
                                p.horaFinal = e;
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: TextFormField(
                              decoration: standardDecoration('Hora Final'),
                              keyboardType: TextInputType.number,
                              inputFormatters: [HoraInputFormatter()],
                              onChanged: (e) {
                                p.horaInicio = e;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  MostrarFotos(fotos: p.fotos, theme: theme),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 8,
                      bottom: 8,
                      left: 8,
                      right: 8,
                    ),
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
                              p.fotos.add(foto.path);
                            });
                          }
                        } else if (result == 'galeria') {
                          final images = await cameraService
                              .escolherDaGaleria();
                          if (images.isNotEmpty) {
                            setState(() {
                              p.fotos.addAll(images.map((e) => e.path));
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
