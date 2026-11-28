import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/features/servicos/domain/calculadora_financeira.dart';
import 'package:lucro_certo/features/servicos/domain/exportacao_csv.dart';
import 'package:lucro_certo/features/servicos/models/periodo.dart';
import 'package:lucro_certo/features/servicos/models/servico.dart';
import 'package:lucro_certo/features/servicos/presentation/formatadores.dart';
import 'package:lucro_certo/features/servicos/presentation/relatorio/relatorio_texto.dart';

String _limpo(String s) => s.replaceAll('\u00A0', ' ');

void main() {
  group('CSV', () {
    test('cabeçalho, decimais com vírgula e escape de ; e aspas', () {
      final csv = exportarServicosCsv([
        Servico(
          id: 7,
          titulo: 'Troca; "especial"',
          cliente: 'Maria',
          categoria: 'profissional',
          valorCobrado: 150.5,
          valorGasto: 20,
          horasTrabalhadas: 2.5,
          dataAgendamento: DateTime(2026, 8, 3, 10, 0),
          prioridade: Servico.prioridadeAlta,
          statusConclusao: true,
        ),
      ]);
      final linhas = csv.split('\n');
      expect(linhas.length, equals(2));
      expect(linhas.first, startsWith('id;titulo;cliente'));
      expect(linhas[1], contains('"Troca; ""especial"""'));
      expect(linhas[1], contains('150,50;20,00;130,50;2,50'));
      expect(linhas[1], contains(';alta;'));
      expect(linhas[1], contains('2026-08-03'));
    });
  });

  group('formatadores', () {
    test('moeda, horas, percentual, compacto', () {
      expect(_limpo(formatarMoeda(1234.5)), equals('R\$ 1.234,50'));
      expect(_limpo(formatarMoeda(-10)), contains('10,00'));
      expect(formatarHoras(2), equals('2 h'));
      expect(formatarHoras(1.5), equals('1,5 h'));
      expect(formatarPercentual(0.123), equals('12,3%'));
      expect(formatarCompacto(1500), equals('1,5 mil'));
      expect(formatarCompacto(2500000), equals('2,5 mi'));
      expect(formatarCompacto(-800), equals('-800'));
    });

    test('rótulos de dia', () {
      final hoje = DateTime(2026, 11, 25);
      expect(rotuloDia(DateTime(2026, 11, 25, 9), hoje: hoje), equals('Hoje'));
      expect(rotuloDia(DateTime(2026, 11, 26), hoje: hoje), equals('Amanhã'));
      expect(rotuloDia(DateTime(2026, 11, 24), hoje: hoje), equals('Ontem'));
      expect(
        rotuloDia(DateTime(2026, 11, 30), hoje: hoje),
        equals('Seg, 30 de nov'),
      );
      expect(
        diaCompleto(DateTime(2026, 11, 23)),
        equals('Segunda-feira, 23 de novembro'),
      );
      expect(mesEAno(DateTime(2026, 3, 1)), equals('Março 2026'));
    });

    test('rótulos de período', () {
      final i = Intervalo.doPeriodo(
        PeriodoFiltro.semana,
        hoje: DateTime(2026, 11, 25),
      )!;
      expect(rotuloPeriodo(PeriodoFiltro.semana, i), equals('23/11 a 29/11'));
      expect(
        rotuloPeriodo(PeriodoFiltro.todos, null),
        equals('Todo o período'),
      );
      expect(
        rotuloPeriodo(
          PeriodoFiltro.personalizado,
          Intervalo(DateTime(2026, 8, 1), DateTime(2026, 8, 20)),
        ),
        equals('01/08/2026 a 20/08/2026'),
      );
    });
  });

  test('texto do relatório segue o exemplo da proposta', () {
    final lista = [
      Servico(
        titulo: 'Instalação',
        valorCobrado: 5000,
        valorGasto: 500,
        horasTrabalhadas: 70,
        dataAgendamento: DateTime(2026, 8, 10),
        statusConclusao: true,
        statusPagamento: true,
      ),
    ];
    final intervalo = Intervalo(DateTime(2026, 8, 1), DateTime(2026, 8, 20));
    final resumo = CalculadoraFinanceira.calcular(
      lista,
      intervalo: intervalo,
      hoje: DateTime(2026, 8, 25),
    );
    final texto = _limpo(
      montarRelatorioTexto(
        rotuloPeriodo: '01/08 a 20/08',
        resumo: resumo,
        intervalo: intervalo,
        geradoEm: DateTime(2026, 8, 25),
      ),
    );

    expect(texto, contains('Lucro Certo'));
    expect(texto, contains('(01/08/2026 a 20/08/2026)'));
    expect(texto, contains('Recebido: R\$ 5.000,00'));
    expect(texto, contains('Gastos/investimento: R\$ 500,00'));
    expect(texto, contains('Lucro: R\$ 4.500,00'));
    expect(texto, contains('Horas trabalhadas: 70 h'));
    expect(texto, contains('Lucro médio por dia: R\$ 225,00'));
    expect(texto, contains('Lucro médio por hora: R\$ 64,29'));
    expect(texto, contains('Mais lucrativo: Instalação'));
    expect(texto.contains('A receber: R\$ 0,00'), isTrue);
    expect(texto.contains('lucro previsto'), isFalse);
  });

  test('texto do relatório vazio não quebra', () {
    final texto = montarRelatorioTexto(
      rotuloPeriodo: 'Todo o período',
      resumo: CalculadoraFinanceira.calcular(const []),
    );
    expect(texto, contains('Lucro médio por dia: -'));
  });
}
