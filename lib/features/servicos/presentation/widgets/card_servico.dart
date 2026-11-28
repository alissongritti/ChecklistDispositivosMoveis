import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

import '../../models/servico.dart';
import '../categorias.dart';
import '../formatadores.dart';

/// Cartão de uma tarefa/serviço, usado na Agenda e na lista de Tarefas.
class CardServico extends StatelessWidget {
  final Servico servico;
  final VoidCallback? onTap;
  final ValueChanged<bool?>? onCheckChanged;

  /// Toque no selo "A receber / Pago". Se nulo, o selo não é clicável.
  final VoidCallback? onTogglePago;

  const CardServico({
    super.key,
    required this.servico,
    this.onTap,
    this.onCheckChanged,
    this.onTogglePago,
  });

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final sem = context.semantica;
    final s = servico;
    final corCat = corCategoria(sem, s.categoria);
    final atrasada = s.estaAtrasado();
    final temCliente = s.cliente != null && s.cliente!.isNotEmpty;
    final temEndereco = s.endereco != null && s.endereco!.isNotEmpty;

    final detalhes = <Widget>[
      _Info(
        icone: iconeCategoria(s.categoria),
        texto: nomeCategoria(s.categoria),
        cor: corCat,
        negrito: true,
      ),
      if (s.horario != null && s.horario!.isNotEmpty)
        _Info(
          icone: Icons.schedule,
          texto: s.horario!,
          cor: cores.onSurfaceVariant,
        ),
      if (s.prioridade == Servico.prioridadeAlta && !s.statusConclusao)
        _Info(icone: Icons.flag, texto: 'Alta', cor: sem.perigo, negrito: true),
      if (atrasada)
        _Info(
          icone: Icons.warning_amber_rounded,
          texto: 'Atrasada',
          cor: sem.perigo,
          negrito: true,
        ),
      if (s.horasTrabalhadas > 0)
        _Info(
          icone: Icons.timer_outlined,
          texto: formatarHoras(s.horasTrabalhadas),
          cor: cores.onSurfaceVariant,
        ),
    ];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: s.statusConclusao
          ? cores.surfaceContainerLowest
          : cores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: atrasada
              ? sem.perigo.withValues(alpha: 0.5)
              : cores.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: s.statusConclusao, onChanged: onCheckChanged),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.titulo,
                        style: context.textos.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: s.statusConclusao
                              ? TextDecoration.lineThrough
                              : null,
                          color: s.statusConclusao
                              ? cores.onSurfaceVariant
                              : cores.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(spacing: 12, runSpacing: 2, children: detalhes),
                      if (temCliente)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Cliente: ${s.cliente}',
                            style: context.textos.bodySmall?.copyWith(
                              color: cores.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (temEndereco)
                        Text(
                          s.endereco!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textos.bodySmall?.copyWith(
                            color: cores.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (s.valorCobrado > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatarMoeda(s.valorCobrado),
                        style: context.textos.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: sem.sucesso,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (s.statusConclusao || s.statusPagamento)
                        _SeloPagamento(
                          pago: s.statusPagamento,
                          onTap: onTogglePago,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.icone,
    required this.texto,
    required this.cor,
    this.negrito = false,
  });

  final IconData icone;
  final String texto;
  final Color cor;
  final bool negrito;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: cor),
        const SizedBox(width: 3),
        Text(
          texto,
          style: context.textos.labelMedium?.copyWith(
            color: cor,
            fontWeight: negrito ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class _SeloPagamento extends StatelessWidget {
  const _SeloPagamento({required this.pago, this.onTap});

  final bool pago;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantica;
    final cor = pago ? sem.sucesso : sem.aviso;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: cor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pago ? Icons.check_circle : Icons.schedule,
              size: 13,
              color: cor,
            ),
            const SizedBox(width: 4),
            Text(
              pago ? 'Pago' : 'A receber',
              style: context.textos.labelSmall?.copyWith(
                color: cor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
