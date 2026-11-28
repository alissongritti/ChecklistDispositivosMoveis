import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

/// Cartão de indicador: ícone colorido, título, valor e legenda opcional.
class CartaoMetrica extends StatelessWidget {
  const CartaoMetrica({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
    this.legenda,
    this.destaque = false,
  });

  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final String? legenda;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cores.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: destaque ? 22 : 18,
              backgroundColor: cor.withValues(alpha: 0.16),
              child: Icon(icone, color: cor, size: destaque ? 24 : 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: context.textos.labelMedium?.copyWith(
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      valor,
                      style:
                          (destaque
                                  ? context.textos.headlineMedium
                                  : context.textos.titleLarge)
                              ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (legenda != null)
                    Text(
                      legenda!,
                      style: context.textos.bodySmall?.copyWith(
                        color: cores.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
