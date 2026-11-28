import 'package:flutter/material.dart';
import 'package:lucro_certo/core/utils/datas.dart';

import '../../data/banco_servicos.dart';
import '../../models/servico.dart';
import '../acoes_servico.dart';
import '../categorias.dart';
import '../formatadores.dart';
import '../widgets/botao_tema.dart';
import '../widgets/card_servico.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/servico_deslizavel.dart';
import 'tela_arquivados.dart';

enum _FiltroStatus { todas, pendentes, concluidas, aReceber, atrasadas }

/// Lista completa de tarefas, com busca e filtros por categoria e situação.
class TelaTarefas extends StatefulWidget {
  const TelaTarefas({super.key});

  @override
  State<TelaTarefas> createState() => _TelaTarefasState();
}

class _TelaTarefasState extends State<TelaTarefas> {
  List<Servico> _todos = [];
  bool _carregando = true;
  String _busca = '';
  String _categoria = 'todas';
  _FiltroStatus _status = _FiltroStatus.todas;
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    BancoServicos.alteracoes.addListener(_carregar);
    _carregar();
  }

  @override
  void dispose() {
    BancoServicos.alteracoes.removeListener(_carregar);
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final lista = await BancoServicos.listarAtivos();
      if (!mounted) return;
      setState(() {
        _todos = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao carregar dados: $e')));
    }
  }

  static String _semAcento(String t) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const para = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
    var r = t;
    for (var i = 0; i < de.length; i++) {
      r = r.replaceAll(de[i], para[i]);
    }
    return r.toLowerCase();
  }

  List<Servico> get _filtrados {
    final termo = _semAcento(_busca.trim());
    return _todos.where((s) {
      if (_categoria != 'todas' && s.categoria.toLowerCase() != _categoria) {
        return false;
      }
      switch (_status) {
        case _FiltroStatus.todas:
          break;
        case _FiltroStatus.pendentes:
          if (s.statusConclusao) return false;
        case _FiltroStatus.concluidas:
          if (!s.statusConclusao) return false;
        case _FiltroStatus.aReceber:
          if (!s.aReceber) return false;
        case _FiltroStatus.atrasadas:
          if (!s.estaAtrasado()) return false;
      }
      if (termo.isEmpty) return true;
      final campos = [
        s.titulo,
        s.cliente ?? '',
        s.observacoes ?? '',
        s.endereco ?? '',
      ];
      return campos.any((c) => _semAcento(c).contains(termo));
    }).toList();
  }

  /// Intercala cabeçalhos de data (String) com os serviços.
  List<Object> _comCabecalhos(List<Servico> lista) {
    final itens = <Object>[];
    DateTime? ultimo;
    for (final s in lista) {
      final dia = somenteData(s.dataAgendamento);
      if (ultimo == null || !mesmoDia(ultimo, dia)) {
        itens.add(dia);
        ultimo = dia;
      }
      itens.add(s);
    }
    return itens;
  }

  void _arquivar(Servico s) {
    setState(() => _todos.removeWhere((x) => x.id == s.id));
    AcoesServico.arquivar(context, s);
  }

  void _excluir(Servico s) {
    setState(() => _todos.removeWhere((x) => x.id == s.id));
    AcoesServico.excluir(context, s);
  }

  String _nomeStatus(_FiltroStatus f) {
    switch (f) {
      case _FiltroStatus.todas:
        return 'Todas';
      case _FiltroStatus.pendentes:
        return 'Pendentes';
      case _FiltroStatus.concluidas:
        return 'Concluídas';
      case _FiltroStatus.aReceber:
        return 'A receber';
      case _FiltroStatus.atrasadas:
        return 'Atrasadas';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;
    final itens = _comCabecalhos(lista);
    final filtrando =
        _busca.isNotEmpty ||
        _categoria != 'todas' ||
        _status != _FiltroStatus.todas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarefas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: 'Ver arquivados',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TelaArquivados()),
            ),
          ),
          const BotaoTema(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: TextField(
              controller: _buscaController,
              onChanged: (v) => setState(() => _busca = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar por título, cliente ou endereço',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busca.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _buscaController.clear();
                          setState(() => _busca = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final f in _FiltroStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_nomeStatus(f)),
                      selected: _status == f,
                      onSelected: (_) => setState(() => _status = f),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final c in ['todas', ...chavesCategorias])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        c == 'todas' ? 'Todas as categorias' : nomeCategoria(c),
                      ),
                      selected: _categoria == c,
                      onSelected: (_) => setState(() => _categoria = c),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 8),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : itens.isEmpty
                ? EstadoVazio(
                    icone: filtrando ? Icons.search_off : Icons.inbox_outlined,
                    titulo: filtrando
                        ? 'Nenhuma tarefa encontrada'
                        : 'Nenhuma tarefa ainda',
                    mensagem: filtrando
                        ? 'Tente outra busca ou limpe os filtros.'
                        : 'Crie sua primeira tarefa para começar a acompanhar seus ganhos.',
                  )
                : RefreshIndicator(
                    onRefresh: _carregar,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: itens.length,
                      itemBuilder: (context, i) {
                        final item = itens[i];
                        if (item is DateTime) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
                            child: Text(
                              rotuloDia(item),
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          );
                        }
                        final s = item as Servico;
                        return ServicoDeslizavel(
                          servico: s,
                          onArquivar: () => _arquivar(s),
                          onExcluir: () => _excluir(s),
                          child: CardServico(
                            servico: s,
                            onTap: () => AcoesServico.abrirEdicao(context, s),
                            onCheckChanged: (_) =>
                                AcoesServico.alternarConclusao(context, s),
                            onTogglePago: () =>
                                AcoesServico.alternarPagamento(s),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AcoesServico.abrirNovo(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova tarefa'),
      ),
    );
  }
}
