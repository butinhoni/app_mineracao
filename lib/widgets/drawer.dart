import 'package:flutter/material.dart';

class Gaveta extends StatelessWidget {
  final ThemeData theme;
  const Gaveta({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.primaryColor),
            child: Column(
              children: [
                Text(
                  'Levantamentos de Campo',
                  style: theme.textTheme.titleLarge,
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
                Text('Apropriações', style: theme.textTheme.titleMedium),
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
                Text('Contadores', style: theme.textTheme.titleMedium),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(context, '/carregamentos');
            },
          ),
        ],
      ),
    );
  }
}
