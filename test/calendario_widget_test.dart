import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/features/servicos/models/resumo_dia.dart';
import 'package:lucro_certo/features/servicos/presentation/widgets/calendario_mensal.dart';

Widget _app(ThemeData tema, CalendarioMensal calendario) => MaterialApp(
  theme: tema,
  home: Scaffold(body: SingleChildScrollView(child: calendario)),
);

CalendarioMensal _calendario({
  required void Function(DateTime) aoSelecionar,
  bool semanal = false,
}) {
  return CalendarioMensal(
    referencia: DateTime(2026, 11, 1),
    selecionado: DateTime(2026, 11, 25),
    semanal: semanal,
    marcadores: const {'2026-11-10': ResumoDia(total: 2, concluidas: 1)},
    onSelecionar: aoSelecionar,
    onAnterior: () {},
    onProximo: () {},
    onHoje: () {},
    onAlternarModo: () {},
  );
}

void main() {
  test(
    'novembro de 2026 começa em domingo: 6 espaços vazios antes do dia 1',
    () {
      final dias = CalendarioMensal.diasDoMes(DateTime(2026, 11, 1));
      expect(dias.length % 7, 0);
      expect(dias.take(6).every((d) => d == null), isTrue);
      expect(dias[6], DateTime(2026, 11, 1));
    },
  );

  test('semana vai de segunda a domingo', () {
    final dias = CalendarioMensal.diasDaSemana(DateTime(2026, 11, 25));
    expect(dias.first, DateTime(2026, 11, 23));
    expect(dias.last, DateTime(2026, 11, 29));
  });

  for (final tema in {
    'claro': AppTheme.claro(),
    'escuro': AppTheme.escuro(),
  }.entries) {
    testWidgets('toque em um dia chama onSelecionar (tema ${tema.key})', (
      t,
    ) async {
      DateTime? escolhido;
      await t.pumpWidget(
        _app(tema.value, _calendario(aoSelecionar: (d) => escolhido = d)),
      );

      expect(find.text('Novembro 2026'), findsOneWidget);
      await t.tap(find.text('15'));
      expect(escolhido, DateTime(2026, 11, 15));
    });
  }

  testWidgets('modo semana mostra só 7 dias', (t) async {
    await t.pumpWidget(
      _app(AppTheme.claro(), _calendario(aoSelecionar: (_) {}, semanal: true)),
    );
    expect(find.text('23'), findsOneWidget);
    expect(find.text('29'), findsOneWidget);
    expect(find.text('15'), findsNothing);
  });
}
