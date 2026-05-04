import 'package:flutter/material.dart';

class BotaoHome extends StatelessWidget {
  const BotaoHome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Widget cartaoPage(String nome, String page) {
      return InkWell(
        onTap: () {
          Navigator.pushNamed(context, page);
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
