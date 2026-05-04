import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/objects/paradas.dart';
import 'package:app_campo_mdc/services/formatter.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class CadastroParadas extends StatefulWidget {
  const CadastroParadas({super.key});

  @override
  State<CadastroParadas> createState() => _CadastroParadasState();
}

class _CadastroParadasState extends State<CadastroParadas> {
  List<Parada> paradas = [];

  void _addParada() {
    setState(() {
      paradas.add(Parada(data: DateTime.now()));
    });
  }

  void _rmvParada(int index) {
    setState(() {
      paradas.removeAt(index);
    });
  }

  void _postTudo(List<Parada> paradas) {}

  //linhas
  final List<String> numeroLinhas = ['Linha 01', 'Linha 02'];

  //motivos
  final List<String> _motivos = ['Troca de Martelo', 'Outro'];

  //horas
  final List<String> _turnos = ['Diurno', 'Noturno'];

  @override
  void initState() {
    super.initState();
    paradas.add(Parada(data: DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: Text('Paradas', style: theme.textTheme.titleLarge),
        iconTheme: theme.iconTheme,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addParada,
        child: const Icon(Icons.add),
      ),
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
                        setState(() {
                          p.planta = e ?? "?";
                        });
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
                      decoration: standardDecoration('Motivo'),
                      hint: Text('Motivo'),
                      onChanged: (e) {
                        setState(() {
                          p.motivo = e ?? '?';
                        });
                      },
                      items: _motivos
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
                        setState(() {
                          p.turno = e ?? "?";
                        });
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
                                setState(() {
                                  p.horaFinal = e;
                                });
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
                                setState(() {
                                  p.horaInicio = e;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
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
