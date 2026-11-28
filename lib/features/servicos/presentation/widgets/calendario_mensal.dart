import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/utils/datas.dart';

import '../../models/resumo_dia.dart';
import '../formatadores.dart';

/// Calendário da Agenda, em modo mês ou semana. A semana começa na segunda,
/// igual aos relatórios semanais.
///
/// É "burro" de propósito: quem decide o que acontece ao tocar nas setas ou
/// nos dias é a tela (veja `TelaAgenda`).
class CalendarioMensal extends StatelessWidget {
  const CalendarioMensal({
    super.key,
    required this.referencia,
    required this.selecionado,
    required this.semanal,
    required this.marcadores,
    required this.onSelecionar,
    required this.onAnterior,
    required this.onProximo,
    required this.onHoje,
    required this.onAlternarModo,
  });

  /// Mês exibido (modo mês) ou data da semana exibida (modo semana).
  final DateTime referencia;
  final DateTime selecionado;
  final bool semanal;

  /// Chave 'YYYY-MM-DD' -> quantidade de tarefas do dia.
  final Map<String, ResumoDia> marcadores;
  final ValueChanged<DateTime> onSelecionar;
  final VoidCallback onAnterior;
  final VoidCallback onProximo;
  final VoidCallback onHoje;
  final VoidCallback onAlternarModo;

  static const List<String> _letras = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  static List<DateTime?> diasDoMes(DateTime ref) {
    final primeiro = DateTime(ref.year, ref.month, 1);
    final qtd = DateTime(ref.year, ref.month + 1, 0).day;
    final dias = <DateTime?>[
      for (var i = 0; i < primeiro.weekday - 1; i++) null,
      for (var d = 1; d <= qtd; d++) DateTime(ref.year, ref.month, d),
    ];
    while (dias.length % 7 != 0) {
      dias.add(null);
    }
    return dias;
  }

  static List<DateTime?> diasDaSemana(DateTime ref) {
    final segunda = adicionarDias(ref, -(ref.weekday - 1));
    return [for (var i = 0; i < 7; i++) adicionarDias(segunda, i)];
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final base = semanal ? selecionado : referencia;
    final dias = semanal ? diasDaSemana(selecionado) : diasDoMes(referencia);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      color: cores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cores.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: semanal ? 'Semana anterior' : 'Mês anterior',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: onAnterior,
                ),
                Expanded(
                  child: Text(
                    mesEAno(base),
                    textAlign: TextAlign.center,
                    style: context.textos.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: semanal ? 'Semana seguinte' : 'Próximo mês',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: onProximo,
                ),
                IconButton(
                  tooltip: 'Ir para hoje',
                  icon: const Icon(Icons.today),
                  onPressed: onHoje,
                ),
                IconButton(
                  tooltip: semanal
                      ? 'Mostrar mês inteiro'
                      : 'Mostrar só a semana',
                  icon: Icon(semanal ? Icons.expand_more : Icons.expand_less),
                  onPressed: onAlternarModo,
                ),
              ],
            ),
            Row(
              children: [
                for (final letra in _letras)
                  Expanded(
                    child: Center(
                      child: Text(
                        letra,
                        style: context.textos.labelMedium?.copyWith(
                          color: cores.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < dias.length; i += 7)
              Row(
                children: [
                  for (var j = i; j < i + 7; j++)
                    Expanded(child: _celula(context, dias[j])),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _celula(BuildContext context, DateTime? data) {
    if (data == null) return const SizedBox(height: 48);

    final cores = context.cores;
    final sem = context.semantica;
    final ehSelecionado = mesmoDia(data, selecionado);
    final ehHoje = mesmoDia(data, DateTime.now());
    final resumo = marcadores[chaveDia(data)];

    Color? corPonto;
    if (resumo != null) {
      corPonto = resumo.tudoConcluido ? sem.sucesso : cores.primary;
    }

    return Semantics(
      button: true,
      selected: ehSelecionado,
      label:
          '${data.day} de ${mesesPt[data.month - 1]}'
          '${resumo == null ? '' : ', ${resumo.total} tarefa(s)'}',
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onSelecionar(data),
        child: SizedBox(
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ehSelecionado ? cores.primary : null,
                  border: ehHoje && !ehSelecionado
                      ? Border.all(color: cores.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${data.day}',
                  style: TextStyle(
                    color: ehSelecionado ? cores.onPrimary : cores.onSurface,
                    fontWeight: ehSelecionado || ehHoje
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: corPonto == null
                    ? null
                    : Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: corPonto,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
