// lib/core/utils/numeros.dart
import 'package:intl/intl.dart';

final NumberFormat _formatoCampo = NumberFormat('0.##', 'pt_BR');

/// Converte o texto digitado pelo usuário em número.
///
/// Aceita vírgula ou ponto como separador decimal e ignora "R$" e espaços:
/// "12,50" -> 12.5 | "1.234,56" -> 1234.56 | "1,234.56" -> 1234.56
/// "1.234.567" -> 1234567 (vários pontos = separador de milhar).
/// Retorna null se estiver vazio ou inválido.
double? parseDecimal(String? texto) {
  if (texto == null) return null;
  var t = texto.trim().replaceAll(RegExp(r'[^0-9,.]'), '');
  if (t.isEmpty) return null;

  final ultimaVirgula = t.lastIndexOf(',');
  final ultimoPonto = t.lastIndexOf('.');

  if (ultimaVirgula >= 0 && ultimoPonto >= 0) {
    // O último separador é o decimal; o outro é milhar.
    if (ultimaVirgula > ultimoPonto) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    } else {
      t = t.replaceAll(',', '');
    }
  } else if (ultimaVirgula >= 0) {
    if (t.indexOf(',') != ultimaVirgula) return null; // "1,2,3" é inválido
    t = t.replaceAll(',', '.');
  } else if (ultimoPonto >= 0 && t.indexOf('.') != ultimoPonto) {
    t = t.replaceAll('.', '');
  }
  return double.tryParse(t);
}

/// Número -> texto para preencher um campo de edição ("150", "1,5").
/// Zero vira vazio, para o campo não parecer preenchido à toa.
String numeroParaCampo(double valor) =>
    valor == 0 ? '' : _formatoCampo.format(valor);
