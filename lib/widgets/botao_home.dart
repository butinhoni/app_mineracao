import 'package:flutter/material.dart';

class BotaoHome extends StatelessWidget {
  final String nome;
  final String rota;
  final ThemeData theme;

  const BotaoHome({
    super.key,
    required this.nome,
    required this.rota,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, rota);
      },
      child: SizedBox(
        width: 320,
        child: Card(
          color: theme.colorScheme.secondary,
          child: Padding(
            padding: const EdgeInsetsGeometry.all(12),
            child: Text(nome, style: theme.textTheme.displaySmall),
          ),
        ),
      ),
    );
  }
}
