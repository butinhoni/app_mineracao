import 'dart:convert';
import 'package:app_campo_mdc/objects/dados.dart';
import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/services/api.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart';

class ContadorEscavadeiraPage extends StatefulWidget {
  const ContadorEscavadeiraPage({super.key});

  @override
  State<ContadorEscavadeiraPage> createState() =>
      _ContadorEscavadeiraPageState();
}

class _ContadorEscavadeiraPageState extends State<ContadorEscavadeiraPage> {
  Map<String, int> contadores = {'Minério': 0, 'Estéril': 0};

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final ultimoHIni = prefs.getDouble('hinie');

    setState(() {
      contadores.forEach((key, value) {
        contadores[key] = prefs.getInt(key) ?? 0;
        if (ultimoHIni != null) {
          _hIni.text = prefs.getDouble('hinie').toString();
        }
      });
    });
  }

  Future<void> _salvarDado(String linha, int valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(linha, valor);
  }

  Future<void> _salvarHorimetro(String chave, double valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(chave, valor);
  }

  void _incrementar(String linha) {
    setState(() {
      contadores[linha] = contadores[linha]! + 1;
    });
    _salvarDado(linha, contadores[linha]!);
  }

  void _decrementar(String linha) {
    setState(() {
      if (contadores[linha]! > 0) {
        contadores[linha] = contadores[linha]! - 1;
        _salvarDado(linha, contadores[linha]!);
      }
    });
  }

  void _inputHorimetro(String h) async {
    final valor = double.parse(h);
    _salvarHorimetro('hinie', valor);
  }

  //controllers
  final _hIni = TextEditingController();
  final _hFim = TextEditingController();

  void _salvarHorimetros() async {
    final user = await AppStorage.getNome();
    final escavadeira = await AppStorage.getEscavadeira();
    final dados = {
      'data': DateTime.now().toIso8601String(),
      'equipamento': escavadeira ?? 'escavadeira',
      'horimetro_inicio': _hIni.text,
      'horimetro_fim': _hFim.text,
      'operador_registro': user,
    };

    final url = Uri.parse("${api()}/post_horimetros");

    try {
      final response = await post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(dados),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Horimetros enviados com sucesso!')),
        );

        final prefs = await SharedPreferences.getInstance();

        await prefs.setDouble('hinie', double.parse(_hFim.text));

        setState(() {
          _hIni.text = _hFim.text;
        });
      } else {
        throw Exception('Erro no server ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro no app $e')));
    }
  }

  void _salvarCarregamentos(final String tipo, final int qtd) async {
    final user = await AppStorage.getNome();
    final escavadeira = await AppStorage.getEscavadeira();
    final dados = {
      "data": DateTime.now().toIso8601String(),
      "tipo_equipamento": "Escavadeira",
      "quantidade": qtd.toString(),
      "equipamento": escavadeira,
      "tipo_carga": tipo,
      "operador_registro": user,
    };

    final url = Uri.parse('${api()}/post_carregamentos');

    try {
      final response = await post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(dados),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$tipo salvo com sucesso!')));

        final prefs = await SharedPreferences.getInstance();
        prefs.setInt(tipo, 0);
      } else {
        throw Exception('Erro no server ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro no app $e')));
    }
  }

  void _salvarTudo() async {
    _salvarHorimetros();
    contadores.forEach((k, v) {
      _salvarCarregamentos(k, v);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _carregarDados();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Escavadeira', style: theme.textTheme.titleLarge),
        backgroundColor: theme.primaryColor,
        iconTheme: theme.iconTheme,
      ),
      persistentFooterButtons: [
        FloatingActionButton(
          onPressed: () {
            _salvarTudo();
          },
          child: Icon(Icons.save),
        ),
      ],
      body: Column(
        children: [
          Column(
            children: contadores.keys.map((linha) {
              return Column(
                children: [
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(linha, style: const TextStyle(fontSize: 18)),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () => _decrementar(linha),
                                icon: const Icon(Icons.remove, size: 50),
                              ),

                              Text(
                                '${contadores[linha]}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              IconButton(
                                onPressed: () => _incrementar(linha),
                                icon: const Icon(Icons.add, size: 50),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    decoration: standardDecoration('Horimetro Inicial'),
                    keyboardType: TextInputType.number,
                    controller: _hIni,
                    onChanged: (e) => _inputHorimetro(e),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    decoration: standardDecoration('Horimetro Final'),
                    keyboardType: TextInputType.number,
                    controller: _hFim,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
