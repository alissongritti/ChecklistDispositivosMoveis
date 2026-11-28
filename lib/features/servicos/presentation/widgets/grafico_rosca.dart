import 'dart:math' as math;

import 'package:flutter/material.dart';

class FatiaGrafico {
  const FatiaGrafico({
    required this.rotulo,
    required this.valor,
    required this.cor,
  });
  final String rotulo;
  final double valor;
  final Color cor;
}

/// Gráfico de rosca (donut). Só considera fatias com valor positivo.
/// O [centro] (ex.: o total) é desenhado no meio.
class GraficoRosca extends StatelessWidget {
  const GraficoRosca({
    super.key,
    required this.fatias,
    this.tamanho = 150,
    this.espessura = 22,
    this.centro,
  });

  final List<FatiaGrafico> fatias;
  final double tamanho;
  final double espessura;
  final Widget? centro;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(tamanho, tamanho),
            painter: _PintorRosca(fatias: fatias, espessura: espessura),
          ),
          if (centro != null)
            Padding(
              padding: EdgeInsets.all(espessura + 8),
              child: Center(child: centro),
            ),
        ],
      ),
    );
  }
}

class _PintorRosca extends CustomPainter {
  _PintorRosca({required this.fatias, required this.espessura});

  final List<FatiaGrafico> fatias;
  final double espessura;

  @override
  void paint(Canvas canvas, Size size) {
    final positivas = fatias.where((f) => f.valor > 0).toList();
    final total = positivas.fold<double>(0, (s, f) => s + f.valor);
    if (total <= 0) return;

    final rect = Rect.fromLTWH(
      espessura / 2,
      espessura / 2,
      size.width - espessura,
      size.height - espessura,
    );

    // Uma única fatia ocupa o círculo todo (sem fresta).
    final fresta = positivas.length > 1 ? 0.04 : 0.0;
    var inicio = -math.pi / 2;

    for (final f in positivas) {
      final varredura = (f.valor / total) * 2 * math.pi;
      canvas.drawArc(
        rect,
        inicio + fresta / 2,
        math.max(varredura - fresta, 0.001),
        false,
        Paint()
          ..color = f.cor
          ..style = PaintingStyle.stroke
          ..strokeWidth = espessura,
      );
      inicio += varredura;
    }
  }

  @override
  bool shouldRepaint(covariant _PintorRosca antigo) =>
      antigo.fatias != fatias || antigo.espessura != espessura;
}
