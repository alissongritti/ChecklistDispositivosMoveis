// lib/core/utils/formatador_decimal.dart
import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Limita o campo a dígitos e um único separador decimal. O ponto digitado
/// vira vírgula (padrão brasileiro) e as casas decimais são limitadas.
class FormatadorDecimal extends TextInputFormatter {
  FormatadorDecimal({this.casas = 2});

  final int casas;
  static final RegExp _valido = RegExp(r'^\d*(,\d*)?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antigo,
    TextEditingValue novo,
  ) {
    final texto = novo.text.replaceAll('.', ',');
    if (!_valido.hasMatch(texto)) return antigo;

    final posVirgula = texto.indexOf(',');
    if (posVirgula >= 0 && texto.length - posVirgula - 1 > casas) {
      return antigo;
    }
    if (texto == novo.text) return novo;

    final fim = novo.selection.end < 0
        ? texto.length
        : math.min(novo.selection.end, texto.length);
    return novo.copyWith(
      text: texto,
      selection: TextSelection.collapsed(offset: fim),
      composing: TextRange.empty,
    );
  }
}
