import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

import '../formatadores.dart';

class BarraGrafico {
  const BarraGrafico({required this.rotulo, required this.valor});
  final String rotulo;
  final double valor;
}

/// Gráfico de barras simples (desenhado à mão, sem dependências), com
/// suporte a valores negativos (prejuízo aparece abaixo da linha).
/// Se houver muitas barras, rola na horizontal.
class GraficoBarras extends StatelessWidget {
  const GraficoBarras({
    super.key,
    required this.barras,
    this.altura = 190,
    this.larguraMinimaBarra = 26,
  });

  final List<BarraGrafico> barras;
  final double altura;
  final double larguraMinimaBarra;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantica;
    final cores = context.cores;

    return LayoutBuilder(
      builder: (context, restricoes) {
        final larguraNecessaria = barras.length * larguraMinimaBarra;
        final largura = math.max(restricoes.maxWidth, larguraNecessaria);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: largura,
            height: altura,
            child: CustomPaint(
              painter: _PintorBarras(
                barras: barras,
                corPositiva: sem.sucesso,
                corNegativa: sem.perigo,
                corTexto: cores.onSurfaceVariant,
                corLinha: cores.outlineVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PintorBarras extends CustomPainter {
  _PintorBarras({
    required this.barras,
    required this.corPositiva,
    required this.corNegativa,
    required this.corTexto,
    required this.corLinha,
  });

  final List<BarraGrafico> barras;
  final Color corPositiva;
  final Color corNegativa;
  final Color corTexto;
  final Color corLinha;

  static const double _topo = 18;
  static const double _rodape = 22;

  void _texto(
    Canvas canvas,
    String texto,
    double centroX,
    double y, {
    bool negrito = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: 10,
          color: corTexto,
          fontWeight: negrito ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.drawText(tp, centroX, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (barras.isEmpty) return;

    final altUtil = size.height - _topo - _rodape;
    final maiorPositivo = barras.fold<double>(
      0,
      (m, b) => math.max(m, b.valor),
    );
    final maiorNegativo = barras.fold<double>(
      0,
      (m, b) => math.max(m, -b.valor),
    );
    final total = maiorPositivo + maiorNegativo;
    if (total <= 0) return;

    final yBase = _topo + altUtil * (maiorPositivo / total);
    final slot = size.width / barras.length;
    final largBarra = math.min(slot * 0.62, 30.0);

    canvas.drawLine(
      Offset(0, yBase),
      Offset(size.width, yBase),
      Paint()
        ..color = corLinha
        ..strokeWidth = 1,
    );

    // Rótulos de valor: em todas as barras se forem poucas; senão, só na maior.
    var indiceMaior = 0;
    for (var i = 0; i < barras.length; i++) {
      if (barras[i].valor.abs() > barras[indiceMaior].valor.abs())
        indiceMaior = i;
    }
    final mostrarTodos = barras.length <= 8;
    final passoRotulo = math.max(1, (26 / slot).ceil());

    for (var i = 0; i < barras.length; i++) {
      final b = barras[i];
      final cx = slot * i + slot / 2;

      if (b.valor != 0) {
        final h = (b.valor.abs() / total) * altUtil;
        final positivo = b.valor > 0;
        final rect = Rect.fromLTWH(
          cx - largBarra / 2,
          positivo ? yBase - h : yBase,
          largBarra,
          math.max(h, 1.5),
        );
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: positivo ? const Radius.circular(4) : Radius.zero,
            topRight: positivo ? const Radius.circular(4) : Radius.zero,
            bottomLeft: positivo ? Radius.zero : const Radius.circular(4),
            bottomRight: positivo ? Radius.zero : const Radius.circular(4),
          ),
          Paint()..color = positivo ? corPositiva : corNegativa,
        );

        if (mostrarTodos || i == indiceMaior) {
          final yTexto = positivo ? rect.top - 13 : rect.bottom + 2;
          _texto(canvas, formatarCompacto(b.valor), cx, yTexto, negrito: true);
        }
      }

      if (i % passoRotulo == 0) {
        _texto(canvas, b.rotulo, cx, size.height - _rodape + 6);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorBarras antigo) =>
      antigo.barras != barras ||
      antigo.corPositiva != corPositiva ||
      antigo.corNegativa != corNegativa ||
      antigo.corTexto != corTexto ||
      antigo.corLinha != corLinha;
}

extension on Canvas {
  /// Desenha [tp] centralizado horizontalmente em [centroX].
  void drawText(TextPainter tp, double centroX, double y) {
    tp.paint(this, Offset(centroX - tp.width / 2, y));
  }
}
