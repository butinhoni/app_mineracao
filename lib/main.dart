import 'package:app_campo_mdc/pages/cadastro_beneficiamento.dart';
import 'package:app_campo_mdc/pages/cadastro_paradas.dart';
import 'package:app_campo_mdc/pages/config.dart';
import 'package:app_campo_mdc/pages/contador_escavadeira.dart';
import 'package:app_campo_mdc/pages/contador_home.dart';
import 'package:app_campo_mdc/pages/home_page.dart';
import 'package:app_campo_mdc/pages/producao.dart';
import 'package:flutter/material.dart';
import 'package:app_campo_mdc/pages/viagens.dart';
import 'package:app_campo_mdc/pages/contador_pa.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final corPreta = Color(0xFF322a28);
    final corLetra = Color(0xFFd6ad6b);
    final Color corSegunda = Color(0xFF885f3f);
    final Color background = Color(0xFFf2ede7);
    final Color backgroundAlt = Color(0xFFfffbf3);
    return MaterialApp(
      theme:
          ThemeData.from(
            colorScheme: ColorScheme.fromSeed(seedColor: corPreta).copyWith(
              primary: corPreta,
              secondary: corSegunda,
              surface: background,
              surfaceTint: backgroundAlt,
            ),
            textTheme: Typography().white
                .apply(displayColor: corLetra, bodyColor: corPreta)
                .copyWith(
                  titleLarge: Typography.englishLike2018.titleLarge!.copyWith(
                    color: corLetra,
                  ),
                  titleSmall: Typography.englishLike2018.titleSmall!.copyWith(
                    color: corLetra,
                  ),
                ),
          ).copyWith(
            iconTheme: IconThemeData(color: corLetra),
            appBarTheme: AppBarTheme(iconTheme: IconThemeData(color: corLetra)),
          ),
      routes: {
        '/': (context) => HomePage(),
        '/viagens/cadastro': (context) => CadastroViagensPage(),
        '/beneficiamento/cadastro': (context) => CadastroBeneficiamento(),
        '/paradas/cadastro': (context) => CadastroParadas(),
        '/carregamentos': (context) => ContadorHome(),
        '/carregamentos/config': (context) => ConfiguracoesPage(),
        '/carregamentos/pa': (context) => ContadorCarregamentosPage(),
        '/carregamentos/escavadeira': (context) => ContadorEscavadeiraPage(),
        '/producao/cadastro': (context) => ProducaoPage(),
      },
    );
  }
}
