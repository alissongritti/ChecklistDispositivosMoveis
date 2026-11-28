import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/tema/tema_controller.dart';

/// Botão de atalho (sol/lua) para alternar entre tema claro e escuro.
/// A escolha completa (incluindo "seguir o sistema") fica em Ajustes.
class BotaoTema extends StatelessWidget {
  const BotaoTema({super.key});

  @override
  Widget build(BuildContext context) {
    final escuro = context.escuro;
    return IconButton(
      tooltip: escuro ? 'Mudar para tema claro' : 'Mudar para tema escuro',
      icon: Icon(escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () => temaController.alternar(Theme.of(context).brightness),
    );
  }
}
