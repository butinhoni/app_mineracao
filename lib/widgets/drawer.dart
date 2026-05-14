import 'package:app_campo_mdc/objects/dados.dart';
import 'package:flutter/material.dart';

class Gaveta extends StatefulWidget {
  final ThemeData theme;
  const Gaveta({super.key, required this.theme});

  @override
  State<Gaveta> createState() => _GavetaState();
}

class _GavetaState extends State<Gaveta> {
  bool superUser = false;

  @override
  void initState() {
    super.initState();
    checkUser();
  }

  Future<void> checkUser() async {
    final user = await AppStorage.getNome();
    final result = user == 'guilhermebutinhoni';
    setState(() {
      superUser = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: widget.theme.primaryColor),
            child: Column(
              children: [
                Text(
                  'Levantamentos de Campo',
                  style: widget.theme.textTheme.titleLarge,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Image(image: AssetImage('assets/logo_escuro.png')),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            title: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 10),
                  child: Icon(Icons.assignment_outlined),
                ),
                Text('Apropriações', style: widget.theme.textTheme.titleMedium),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(context, '/');
            },
          ),

          ListTile(
            title: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 10),
                  child: Icon(Icons.add_rounded),
                ),
                Text('Contadores', style: widget.theme.textTheme.titleMedium),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(context, '/carregamentos');
            },
          ),
          if (superUser) ...[
            ListTile(
              leading: Icon(Icons.production_quantity_limits),
              title: Text('Produção'),
              onTap: () {
                Navigator.pushNamed(context, '/producao/cadastro');
              },
            ),
          ],
        ],
      ),
    );
  }
}
