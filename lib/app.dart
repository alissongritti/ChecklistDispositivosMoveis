// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constantes.dart';
import 'core/tema/app_theme.dart';
import 'core/tema/tema_controller.dart';
import 'features/servicos/presentation/screens/tela_login.dart';

/// Raiz do aplicativo: idioma pt-BR, tema claro/escuro e tela inicial.
/// Reconstrói quando o [TemaController] muda (troca de tema ao vivo).
class LucroCertoApp extends StatelessWidget {
  const LucroCertoApp({super.key, required this.tema});

  final TemaController tema;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tema,
      builder: (context, _) {
        return MaterialApp(
          title: nomeApp,
          debugShowCheckedModeBanner: false,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.claro(),
          darkTheme: AppTheme.escuro(),
          themeMode: tema.modo,
          home: const TelaLogin(),
        );
      },
    );
  }
}
