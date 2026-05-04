import 'package:app_campo_mdc/widgets/botao_home.dart';
import 'package:app_campo_mdc/widgets/drawer.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        title: Text("Apropriações", style: theme.textTheme.titleLarge),
        iconTheme: theme.iconTheme,
      ),
      drawer: Gaveta(theme: theme),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                children: [
                  BotaoHome(
                    nome: 'Lavra',
                    rota: '/viagens/cadastro',
                    theme: theme,
                  ),
                  BotaoHome(
                    nome: 'Beneficiamento',
                    rota: '/beneficiamento/cadastro',
                    theme: theme,
                  ),
                  BotaoHome(
                    nome: 'Paradas',
                    rota: '/paradas/cadastro',
                    theme: theme,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20, right: 10, left: 10),
              child: const Image(
                image: AssetImage('assets/logo_claro.png'),
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
