// lib/features/servicos/domain/exportacao_csv.dart
import 'package:lucro_certo/core/utils/datas.dart';

import '../models/servico.dart';

/// Gera um CSV (separador ";" e decimal com vírgula, que o Excel/Planilhas em
/// português abrem direto).
String exportarServicosCsv(List<Servico> servicos) {
  const cabecalho = [
    'id',
    'titulo',
    'cliente',
    'telefone',
    'categoria',
    'data',
    'horario',
    'prioridade',
    'valor_cobrado',
    'valor_gasto',
    'lucro',
    'horas',
    'concluido',
    'pago',
    'data_pagamento',
    'arquivado',
    'endereco',
    'observacoes',
  ];

  final linhas = <String>[cabecalho.join(';')];
  for (final s in servicos) {
    linhas.add(
      [
        s.id?.toString() ?? '',
        s.titulo,
        s.cliente ?? '',
        s.telefone ?? '',
        s.categoria,
        chaveDia(s.dataAgendamento),
        s.horario ?? '',
        _nomePrioridade(s.prioridade),
        _numero(s.valorCobrado),
        _numero(s.valorGasto),
        _numero(s.lucro),
        _numero(s.horasTrabalhadas),
        s.statusConclusao ? 'sim' : 'nao',
        s.statusPagamento ? 'sim' : 'nao',
        s.dataPagamento == null ? '' : chaveDia(s.dataPagamento!),
        s.arquivado ? 'sim' : 'nao',
        s.endereco ?? '',
        s.observacoes ?? '',
      ].map(_escapar).join(';'),
    );
  }
  return linhas.join('\n');
}

String _nomePrioridade(int p) {
  switch (p) {
    case Servico.prioridadeBaixa:
      return 'baixa';
    case Servico.prioridadeAlta:
      return 'alta';
    default:
      return 'media';
  }
}

String _numero(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

String _escapar(String valor) {
  final precisa =
      valor.contains(';') ||
      valor.contains('"') ||
      valor.contains('\n') ||
      valor.contains('\r');
  if (!precisa) return valor;
  return '"${valor.replaceAll('"', '""')}"';
}
