// lib/features/servicos/presentation/formatadores.dart
import 'package:intl/intl.dart';
import 'package:lucro_certo/core/utils/datas.dart';

import '../models/periodo.dart';

final NumberFormat formatoMoeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
final DateFormat formatoData = DateFormat('dd/MM/yyyy');
final DateFormat formatoDiaMes = DateFormat('dd/MM');
final NumberFormat _formatoHoras = NumberFormat('0.##', 'pt_BR');
final NumberFormat _formatoUmaCasa = NumberFormat('0.#', 'pt_BR');

// Nomes fixos em português: não dependem de dados de locale carregados.
const List<String> mesesPt = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

const List<String> mesesAbreviados = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

/// Índice 0 = segunda-feira (igual a `DateTime.weekday - 1`).
const List<String> diasSemanaPt = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

const List<String> diasSemanaAbreviados = [
  'Seg',
  'Ter',
  'Qua',
  'Qui',
  'Sex',
  'Sáb',
  'Dom',
];

/// 1234.5 -> "R$ 1.234,50"
String formatarMoeda(double valor) => formatoMoeda.format(valor);

/// 2 -> "2 h", 1.5 -> "1,5 h"
String formatarHoras(double horas) => '${_formatoHoras.format(horas)} h';

/// 0.123 -> "12,3%"
String formatarPercentual(double fracao) =>
    '${_formatoUmaCasa.format(fracao * 100)}%';

/// Versão curta para eixos de gráfico: 1500 -> "1,5 mil".
String formatarCompacto(double valor) {
  final a = valor.abs();
  final sinal = valor < 0 ? '-' : '';
  if (a >= 1000000) return '$sinal${_formatoUmaCasa.format(a / 1000000)} mi';
  if (a >= 1000) return '$sinal${_formatoUmaCasa.format(a / 1000)} mil';
  return '$sinal${a.round()}';
}

/// "23 de novembro de 2026"
String dataPorExtenso(DateTime d) =>
    '${d.day} de ${mesesPt[d.month - 1].toLowerCase()} de ${d.year}';

/// "Hoje", "Amanhã", "Ontem" ou "Seg, 23 de nov".
String rotuloDia(DateTime d, {DateTime? hoje}) {
  final h = somenteData(hoje ?? DateTime.now());
  final dia = somenteData(d);
  final diff = diasEntre(h, dia);
  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Amanhã';
  if (diff == -1) return 'Ontem';
  return '${diasSemanaAbreviados[dia.weekday - 1]}, ${dia.day} de ${mesesAbreviados[dia.month - 1]}';
}

/// "Segunda-feira, 23 de novembro"
String diaCompleto(DateTime d) =>
    '${diasSemanaPt[d.weekday - 1]}, ${d.day} de ${mesesPt[d.month - 1].toLowerCase()}';

/// "Novembro 2026"
String mesEAno(DateTime d) => '${mesesPt[d.month - 1]} ${d.year}';

/// Rótulo do período selecionado nos relatórios.
String rotuloPeriodo(PeriodoFiltro periodo, Intervalo? intervalo) {
  if (periodo == PeriodoFiltro.todos || intervalo == null) {
    return 'Todo o período';
  }
  switch (periodo) {
    case PeriodoFiltro.hoje:
      return dataPorExtenso(intervalo.inicio);
    case PeriodoFiltro.semana:
      return '${formatoDiaMes.format(intervalo.inicio)} a ${formatoDiaMes.format(intervalo.fim)}';
    case PeriodoFiltro.mes:
      return mesEAno(intervalo.inicio);
    case PeriodoFiltro.ano:
      return '${intervalo.inicio.year}';
    case PeriodoFiltro.personalizado:
      return '${formatoData.format(intervalo.inicio)} a ${formatoData.format(intervalo.fim)}';
    case PeriodoFiltro.todos:
      return 'Todo o período';
  }
}

String nomePeriodo(PeriodoFiltro periodo) {
  switch (periodo) {
    case PeriodoFiltro.hoje:
      return 'Hoje';
    case PeriodoFiltro.semana:
      return 'Semana';
    case PeriodoFiltro.mes:
      return 'Mês';
    case PeriodoFiltro.ano:
      return 'Ano';
    case PeriodoFiltro.personalizado:
      return 'Personalizado';
    case PeriodoFiltro.todos:
      return 'Tudo';
  }
}

/// "09:30" a partir de hora e minuto.
String formatarHorario(int hora, int minuto) =>
    '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';
