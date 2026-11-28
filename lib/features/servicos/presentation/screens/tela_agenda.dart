import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/utils/datas.dart';

import '../../data/banco_servicos.dart';
import '../../models/periodo.dart';
import '../../models/resumo_dia.dart';
import '../../models/servico.dart';
import '../acoes_servico.dart';
import '../formatadores.dart';
import '../widgets/botao_tema.dart';
import '../widgets/calendario_mensal.dart';
import '../widgets/card_servico.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/servico_deslizavel.dart';

/// Agenda: calendário no topo e, abaixo, as tarefas do dia escolhido.
/// O botão "+" já cria a tarefa na data selecionada.
class TelaAgenda extends StatefulWidget {
  const TelaAgenda({super.key});

  @override
  State<TelaAgenda> createState() => _TelaAgendaState();
}

class _TelaAgendaState extends State<TelaAgenda> {
  DateTime _selecionado = hojeSemHora();
  DateTime _referencia = hojeSemHora();
  bool _semanal = false;

  List<Servico> _doDia = [];
  Map<String, ResumoDia> _marcadores = {};
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    BancoServicos.alteracoes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    BancoServicos.alteracoes.removeListener(_carregar);
    super.dispose();
  }

  /// Marcadores do mês + 7 dias de folga de cada lado, para que a visão
  /// semanal também funcione quando a semana cruza dois meses.
  Intervalo get _intervaloMarcadores {
    final ini = DateTime(_referencia.year, _referencia.month, 1);
    final fim = DateTime(_referencia.year, _referencia.month + 1, 0);
    return Intervalo(adicionarDias(ini, -7), adicionarDias(fim, 7));
  }

  Future<void> _carregar() async {
    try {
      final dia = await BancoServicos.listarPorDia(_selecionado);
      final marcadores = await BancoServicos.resumoPorDia(_intervaloMarcadores);
      if (!mounted) return;
      setState(() {
        _doDia = dia;
        _marcadores = marcadores;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao carregar a agenda: $e')));
    }
  }

  void _selecionar(DateTime d) {
    setState(() {
      _selecionado = somenteData(d);
      if (_semanal) _referencia = _selecionado;
    });
    _carregar();
  }

  void _mover(int passo) {
    setState(() {
      if (_semanal) {
        _selecionado = adicionarDias(_selecionado, 7 * passo);
        _referencia = _selecionado;
      } else {
        _referencia = DateTime(_referencia.year, _referencia.month + passo, 1);
      }
    });
    _carregar();
  }

  void _irParaHoje() {
    final hoje = hojeSemHora();
    setState(() {
      _selecionado = hoje;
      _referencia = _semanal ? hoje : DateTime(hoje.year, hoje.month, 1);
    });
    _carregar();
  }

  void _alternarModo() {
    setState(() {
      _semanal = !_semanal;
      _referencia = _semanal
          ? _selecionado
          : DateTime(_selecionado.year, _selecionado.month, 1);
    });
    _carregar();
  }

  Future<void> _alternarConclusao(Servico s) async {
    await AcoesServico.alternarConclusao(context, s);
  }

  void _arquivar(Servico s) {
    setState(() => _doDia.removeWhere((x) => x.id == s.id));
    AcoesServico.arquivar(context, s);
  }

  void _excluir(Servico s) {
    setState(() => _doDia.removeWhere((x) => x.id == s.id));
    AcoesServico.excluir(context, s);
  }

  Widget _cabecalhoDia() {
    final cores = context.cores;
    final feitas = _doDia.where((s) => s.statusConclusao).length;
    final lucroDia = _doDia
        .where((s) => s.statusConclusao)
        .fold<double>(0, (soma, s) => soma + s.lucro);
    final temFinanceiro = _doDia.any((s) => s.statusConclusao && s.temValores);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diaCompleto(_selecionado),
                  style: context.textos.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _doDia.isEmpty
                      ? 'Nada agendado'
                      : '${_doDia.length} tarefa(s) • $feitas concluída(s)',
                  style: context.textos.bodySmall?.copyWith(
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (temFinanceiro)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Lucro do dia',
                  style: context.textos.labelSmall?.copyWith(
                    color: cores.onSurfaceVariant,
                  ),
                ),
                Text(
                  formatarMoeda(lucroDia),
                  style: context.textos.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: lucroDia >= 0
                        ? context.semantica.sucesso
                        : context.semantica.perigo,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agenda'), actions: const [BotaoTema()]),
      body: Column(
        children: [
          CalendarioMensal(
            referencia: _referencia,
            selecionado: _selecionado,
            semanal: _semanal,
            marcadores: _marcadores,
            onSelecionar: _selecionar,
            onAnterior: () => _mover(-1),
            onProximo: () => _mover(1),
            onHoje: _irParaHoje,
            onAlternarModo: _alternarModo,
          ),
          _cabecalhoDia(),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _doDia.isEmpty
                ? EstadoVazio(
                    icone: Icons.event_available_outlined,
                    titulo: 'Dia livre',
                    mensagem: 'Toque em "Nova tarefa" para agendar algo para este dia.',
                    acao: FilledButton.tonalIcon(
                      onPressed: () =>
                          AcoesServico.abrirNovo(context, data: _selecionado),
                      icon: const Icon(Icons.add),
                      label: const Text('Nova tarefa'),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: _doDia.length,
                    itemBuilder: (context, i) {
                      final s = _doDia[i];
                      return ServicoDeslizavel(
                        servico: s,
                        onArquivar: () => _arquivar(s),
                        onExcluir: () => _excluir(s),
                        child: CardServico(
                          servico: s,
                          onTap: () => AcoesServico.abrirEdicao(context, s),
                          onCheckChanged: (_) => _alternarConclusao(s),
                          onTogglePago: () => AcoesServico.alternarPagamento(s),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AcoesServico.abrirNovo(context, data: _selecionado),
        icon: const Icon(Icons.add),
        label: const Text('Nova tarefa'),
      ),
    );
  }
}
