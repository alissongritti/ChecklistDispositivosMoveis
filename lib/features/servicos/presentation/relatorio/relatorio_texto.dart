// lib/features/servicos/presentation/relatorio/relatorio_texto.dart
import 'package:lucro_certo/core/constantes.dart';

import '../../domain/calculadora_financeira.dart';
import '../../models/periodo.dart';
import '../../models/categoria.dart';
import '../formatadores.dart';

/// Monta o relatório em texto, pronto para copiar ou enviar por WhatsApp.
/// Mesmo formato do exemplo da proposta ("Você teve o ganho de...").
String montarRelatorioTexto({
  required String rotuloPeriodo,
  required ResumoDashboard resumo,
  Intervalo? intervalo,
  DateTime? geradoEm,
}) {
  final b = StringBuffer();
  final agora = geradoEm ?? DateTime.now();

  b.writeln('📊 Relatório - $nomeApp');
  b.write('Período: $rotuloPeriodo');
  if (intervalo != null) {
    b.write(
      ' (${formatoData.format(intervalo.inicio)} a ${formatoData.format(intervalo.fim)})',
    );
  }
  b.writeln();
  b.writeln();

  b.writeln('💰 Recebido: ${formatarMoeda(resumo.caixaRealizado)}');
  b.writeln('🕓 A receber: ${formatarMoeda(resumo.valorAReceber)}');
  b.writeln('🧾 Gastos/investimento: ${formatarMoeda(resumo.gastosTotais)}');
  b.writeln('✅ Lucro: ${formatarMoeda(resumo.lucroLiquido)}');
  if (resumo.valorAReceber > 0) {
    b.writeln(
      '   (lucro previsto, com o que falta receber: ${formatarMoeda(resumo.lucroPrevisto)})',
    );
  }
  b.writeln();

  b.writeln('⏱️ Horas trabalhadas: ${formatarHoras(resumo.horasTotais)}');
  b.writeln(
    '🛠️ Serviços: ${resumo.concluidas} concluídos de ${resumo.totalTarefas}',
  );
  b.writeln('📅 Lucro médio por dia: ${_moedaOuTraco(resumo.lucroPorDia)}');
  b.writeln('⏳ Lucro médio por hora: ${_moedaOuTraco(resumo.lucroPorHora)}');
  if (resumo.ticketMedio != null) {
    b.writeln('🎟️ Ticket médio: ${formatarMoeda(resumo.ticketMedio!)}');
  }

  final mais = resumo.maisLucrativo;
  final menos = resumo.menosLucrativo;
  final hora = resumo.melhorPorHora;
  if (mais != null || menos != null || hora != null) {
    b.writeln();
    if (mais != null) {
      b.writeln(
        '🏆 Mais lucrativo: ${mais.servico.titulo} (${formatarMoeda(mais.lucro)})',
      );
    }
    if (menos != null) {
      b.writeln(
        '📉 Menos lucrativo: ${menos.servico.titulo} (${formatarMoeda(menos.lucro)})',
      );
    }
    if (hora != null) {
      b.writeln(
        '⚡ Melhor por hora: ${hora.servico.titulo} (${formatarMoeda(hora.lucroPorHora!)}/h)',
      );
    }
  }

  if (resumo.porCategoria.isNotEmpty) {
    b.writeln();
    b.writeln('Por categoria:');
    for (final c in resumo.porCategoria) {
      b.writeln(
        '• ${nomeCategoria(c.categoria)}: ${formatarMoeda(c.receita)} em ${c.quantidade} item(ns)',
      );
    }
  }

  b.writeln();
  b.write('Gerado em ${formatoData.format(agora)} pelo $nomeApp');
  return b.toString();
}

String _moedaOuTraco(double? valor) =>
    valor == null ? '-' : formatarMoeda(valor);
