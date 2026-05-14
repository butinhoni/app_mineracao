import 'dart:convert';
import 'dart:io';

import 'package:app_campo_mdc/objects/decorations.dart';
import 'package:app_campo_mdc/services/api.dart';
import 'package:app_campo_mdc/services/camera_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ProducaoPage extends StatefulWidget {
  const ProducaoPage({super.key});

  @override
  State<ProducaoPage> createState() => _ProducaoPageState();
}

class _ProducaoPageState extends State<ProducaoPage> {
  DateTime data = DateTime.now();
  final qtdController = TextEditingController();
  File? foto;

  bool salvando = false;

  final cameraService = CameraService.instance;

  Future<void> selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        data = picked;
      });
    }
  }

  Future<void> selecionarFoto() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera),
            title: const Text('Tirar Foto'),
            onTap: () => Navigator.pop(context, 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text('Galeria'),
            onTap: () => Navigator.pop(context, 'galeria'),
          ),
        ],
      ),
    );

    File? imagem;

    if (result == 'camera') {
      imagem = await cameraService.tirarFoto();
    }

    if (result == 'galeria') {
      imagem = await cameraService.escolherUmaFoto();
    }

    if (imagem != null) {
      setState(() {
        foto = imagem;
      });
    }
  }

  Future<void> salvar() async {
    setState(() {
      salvando = true;
    });

    try {
      // ============================
      // ENVIA JSON
      // ============================

      final body = {
        "data": DateFormat('yyyy-MM-dd').format(data),
        "producao": double.parse(qtdController.text.replaceAll(',', '.')),
        "foto": foto != null ? foto!.path : '',
      };

      await http.post(
        Uri.parse('${api()}/post_producao_ouro'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      // ============================
      // ENVIA FOTO
      // ============================

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${api()}/post_pictures'),
      );

      request.files.add(await http.MultipartFile.fromPath('file', foto!.path));

      await request.send();

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Salvo com sucesso')));
      }

      setState(() {
        data = DateTime.now();
        foto = null;
        qtdController.clear();
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro: $e')));
      }
    }

    setState(() {
      salvando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Produção', style: theme.textTheme.titleLarge),
        backgroundColor: theme.primaryColor,
        iconTheme: theme.iconTheme,
      ),
      persistentFooterAlignment: AlignmentDirectional.bottomCenter,
      persistentFooterButtons: [
        salvando
            ? const CircularProgressIndicator()
            : FloatingActionButton(onPressed: salvar, child: Icon(Icons.save)),
      ],
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: theme.colorScheme.surfaceTint,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Produção de Ouro',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Icon(Icons.attach_money),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: selecionarData,
                  child: Text(
                    "Data do Resumo: ${DateFormat('dd/MM/yyyy').format(data)}",
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: qtdController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: standardDecoration('Quantidade Produzida'),
                ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: selecionarFoto,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [Icon(Icons.camera), Text('Selecionar Foto')],
                  ),
                ),

                if (foto != null) ...[
                  const SizedBox(height: 16),
                  Image.file(foto!, height: 100),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
