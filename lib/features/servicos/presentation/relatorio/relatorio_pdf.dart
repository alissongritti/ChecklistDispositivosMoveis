// lib/features/servicos/presentation/relatorio/relatorio_pdf.dart
import 'dart:typed_data';

import 'package:lucro_certo/core/constantes.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/calculadora_financeira.dart';
import '../../models/categoria.dart';
import '../../models/periodo.dart';
import '../../models/servico.dart';
import '../formatadores.dart';

// A fonte padrão do PDF só tem caracteres Latin-1 (acentos do português
// funcionam). Por isso o texto abaixo evita emojis e símbolos especiais.

String _m(double v) => formatarMoeda(v).replaceAll('\u00A0', ' ');
String _mOuTraco(double? v) => v == null ? '-' : _m(v);

/// Gera o relatório do período em PDF (A4).
Future<Uint8List> gerarRelatorioPdf({
  required String rotuloPeriodo,
  required ResumoDashboard resumo,
  required List<Servico> servicos,
  Intervalo? intervalo,
  DateTime? geradoEm,
}) async {
  final doc = pw.Document(title: 'Relatorio - $nomeApp');
  final agora = geradoEm ?? DateTime.now();
  const verde = PdfColors.teal700;

  pw.Widget indicador(String titulo, String valor, {PdfColor? cor}) {
    return pw.Container(
      width: 160,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            titulo,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            valor,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: cor ?? PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  final linhasServicos = <List<String>>[
    for (final s in servicos)
      [
        formatoData.format(s.dataAgendamento),
        s.titulo,
        nomeCategoria(s.categoria),
        s.statusConclusao
            ? (s.statusPagamento ? 'Pago' : 'A receber')
            : 'Pendente',
        _m(s.valorCobrado),
        _m(s.valorGasto),
        _m(s.lucro),
      ],
  ];

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      footer: (ctx) => pw.Container(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Gerado em ${formatoData.format(agora)} - $nomeApp - pagina ${ctx.pageNumber}/${ctx.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
        ),
      ),
      build: (ctx) => [
        pw.Text(
          'Relatorio financeiro',
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            color: verde,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Periodo: $rotuloPeriodo'
          '${intervalo == null ? '' : ' (${formatoData.format(intervalo.inicio)} a ${formatoData.format(intervalo.fim)})'}',
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 16),
        pw.Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            indicador('Recebido', _m(resumo.caixaRealizado)),
            indicador('A receber', _m(resumo.valorAReceber)),
            indicador('Gastos / investimento', _m(resumo.gastosTotais)),
            indicador(
              'Lucro',
              _m(resumo.lucroLiquido),
              cor: resumo.lucroLiquido >= 0
                  ? PdfColors.green800
                  : PdfColors.red800,
            ),
            indicador('Horas trabalhadas', formatarHoras(resumo.horasTotais)),
            indicador(
              'Servicos',
              '${resumo.concluidas} concluidos de ${resumo.totalTarefas}',
            ),
            indicador('Lucro medio por dia', _mOuTraco(resumo.lucroPorDia)),
            indicador('Lucro medio por hora', _mOuTraco(resumo.lucroPorHora)),
            indicador('Ticket medio', _mOuTraco(resumo.ticketMedio)),
          ],
        ),
        if (resumo.maisLucrativo != null ||
            resumo.menosLucrativo != null ||
            resumo.melhorPorHora != null) ...[
          pw.SizedBox(height: 18),
          pw.Text(
            'Destaques',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (resumo.maisLucrativo != null)
            pw.Text(
              'Mais lucrativo: ${resumo.maisLucrativo!.servico.titulo} (${_m(resumo.maisLucrativo!.lucro)})',
            ),
          if (resumo.menosLucrativo != null)
            pw.Text(
              'Menos lucrativo: ${resumo.menosLucrativo!.servico.titulo} (${_m(resumo.menosLucrativo!.lucro)})',
            ),
          if (resumo.melhorPorHora != null)
            pw.Text(
              'Melhor por hora: ${resumo.melhorPorHora!.servico.titulo} (${_m(resumo.melhorPorHora!.lucroPorHora!)}/h)',
            ),
        ],
        if (resumo.porCategoria.isNotEmpty) ...[
          pw.SizedBox(height: 18),
          pw.Text(
            'Por categoria',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Categoria', 'Itens', 'Receita', 'Gastos', 'Lucro'],
            data: [
              for (final c in resumo.porCategoria)
                [
                  nomeCategoria(c.categoria),
                  '${c.quantidade}',
                  _m(c.receita),
                  _m(c.gastos),
                  _m(c.lucro),
                ],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 9,
            ),
            headerDecoration: const pw.BoxDecoration(color: verde),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
            },
          ),
        ],
        if (linhasServicos.isNotEmpty) ...[
          pw.SizedBox(height: 18),
          pw.Text(
            'Servicos do periodo',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Data',
              'Servico',
              'Categoria',
              'Situacao',
              'Cobrado',
              'Gasto',
              'Lucro',
            ],
            data: linhasServicos,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 8,
            ),
            headerDecoration: const pw.BoxDecoration(color: verde),
            cellStyle: const pw.TextStyle(fontSize: 8),
            oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerLeft,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.centerRight,
            },
          ),
        ],
      ],
    ),
  );

  return doc.save();
}

/// Abre o compartilhamento do sistema (WhatsApp, e-mail, Drive...).
Future<void> compartilharPdf(Uint8List bytes, String nomeArquivo) {
  return Printing.sharePdf(bytes: bytes, filename: nomeArquivo);
}

/// Abre a visualização/impressão do sistema.
Future<void> visualizarPdf(Uint8List bytes, String nomeDocumento) {
  return Printing.layoutPdf(onLayout: (_) async => bytes, name: nomeDocumento);
}
