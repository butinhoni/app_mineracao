import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  final TextEditingController _nomeController = TextEditingController();

  String? escavadeiraSelecionada;

  final List<String> escavadeiras = ['XCMG 80ton', 'XCMG 50ton'];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _nomeController.text = prefs.getString('user_nome') ?? '';
      escavadeiraSelecionada = prefs.getString('user_escavadeira');
      escavadeiraSelecionada = escavadeiras.contains(escavadeiraSelecionada)
          ? escavadeiraSelecionada
          : escavadeiras[0];
    });
  }

  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('user_nome', _nomeController.text);
    await prefs.setString('user_escavadeira', escavadeiraSelecionada ?? '');

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Configurações salvas')));
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Configurações', style: theme.textTheme.titleLarge),
        backgroundColor: theme.primaryColor,
        iconTheme: theme.iconTheme,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: standardDecoration('Nome do Operador'),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              decoration: standardDecoration('Escavadeira'),
              hint: Text('Escavadeira'),
              initialValue: escavadeiraSelecionada ?? escavadeiras[0],
              items: escavadeiras
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  escavadeiraSelecionada = value;
                });
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _salvar,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.save),
                    const SizedBox(width: 20),
                    const Text('Salvar'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
