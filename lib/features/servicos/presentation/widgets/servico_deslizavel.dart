import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

import '../../models/servico.dart';

/// Envolve um item de lista para permitir:
/// arrastar para a direita = arquivar | arrastar para a esquerda = excluir.
/// Quem usa deve remover o item da lista local dentro dos callbacks
/// (o Flutter exige que um item dispensado saia da árvore).
class ServicoDeslizavel extends StatelessWidget {
  const ServicoDeslizavel({
    super.key,
    required this.servico,
    required this.onArquivar,
    required this.onExcluir,
    required this.child,
  });

  final Servico servico;
  final VoidCallback onArquivar;
  final VoidCallback onExcluir;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    Widget fundo({
      required Alignment alinhamento,
      required Color cor,
      required Color corTexto,
      required IconData icone,
      required String texto,
      required bool iconeDepois,
    }) {
      final itens = <Widget>[
        Icon(icone, color: corTexto),
        const SizedBox(width: 8),
        Text(
          texto,
          style: TextStyle(color: corTexto, fontWeight: FontWeight.bold),
        ),
      ];
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: alinhamento,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: iconeDepois ? itens.reversed.toList() : itens,
        ),
      );
    }

    return Dismissible(
      key: ValueKey('servico_${servico.id}'),
      background: fundo(
        alinhamento: Alignment.centerLeft,
        cor: cores.primaryContainer,
        corTexto: cores.onPrimaryContainer,
        icone: Icons.archive_outlined,
        texto: 'Arquivar',
        iconeDepois: false,
      ),
      secondaryBackground: fundo(
        alinhamento: Alignment.centerRight,
        cor: cores.errorContainer,
        corTexto: cores.onErrorContainer,
        icone: Icons.delete_outline,
        texto: 'Excluir',
        iconeDepois: true,
      ),
      onDismissed: (direcao) {
        if (direcao == DismissDirection.startToEnd) {
          onArquivar();
        } else {
          onExcluir();
        }
      },
      child: child,
    );
  }
}
