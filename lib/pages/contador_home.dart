import 'package:app_campo_mdc/widgets/botao_home.dart';
import 'package:app_campo_mdc/widgets/drawer.dart';
import 'package:flutter/material.dart';

class ContadorHome extends StatelessWidget {
  const ContadorHome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Contadores de Campo', style: theme.textTheme.titleLarge),
            IconButton(
              onPressed: () {
                Navigator.pushNamed(context, '/carregamentos/config');
              },
              icon: Icon(Icons.settings),
            ),
          ],
        ),
        iconTheme: theme.iconTheme,
      ),
      drawer: Gaveta(theme: theme),
      body: Center(
        child: Column(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  BotaoHome(
                    nome: 'Pá Carregadeira',
                    rota: '/carregamentos/pa',
                    theme: theme,
                  ),
                  BotaoHome(
                    nome: 'Escavadeira',
                    rota: '/carregamentos/escavadeira',
                    theme: theme,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 20),
              child: Image(image: AssetImage('assets/logo_claro.png')),
            ),
          ],
        ),
      ),
    );
  }
}
