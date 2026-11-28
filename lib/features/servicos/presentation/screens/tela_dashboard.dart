import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/utils/datas.dart';
import 'package:lucro_certo/core/utils/links.dart';

import '../../data/banco_servicos.dart';
import '../../domain/calculadora_financeira.dart';
import '../../models/periodo.dart';
import '../../models/servico.dart';
import '../acoes_servico.dart';
import '../categorias.dart';
import '../formatadores.dart';
import '../relatorio/relatorio_pdf.dart';
import '../relatorio/relatorio_texto.dart';
import '../widgets/botao_tema.dart';
import '../widgets/cartao_metrica.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/grafico_barras.dart';
import '../widgets/grafico_rosca.dart';

enum _AcaoRelatorio { copiar, whatsapp, compartilharPdf, visualizarPdf }

/// Relatórios: números, gráficos e destaques de qualquer período, com
/// comparação com o período anterior e exportação (texto, WhatsApp, PDF).
class TelaDashboard extends StatefulWidget {
  const TelaDashboard({super.key});

  @override
  State<TelaDashboard> createState() => _TelaDashboardState();
}

class _TelaDashboardState extends State<TelaDashboard> {
  PeriodoFiltro _periodo = PeriodoFiltro.mes;
  DateTime _referencia = hojeSemHora();
  Intervalo? _personalizado;

  bool _carregando = true;
  List<Servico> _servicos = [];
  ResumoDashboard? _resumo;
  ResumoDashboard? _anterior;
  List<PontoSerie> _serie = [];
  Intervalo? _intervaloAtual;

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

  Intervalo? _intervaloSelecionado() {
    if (_periodo == PeriodoFiltro.todos) return null;
    if (_periodo == PeriodoFiltro.personalizado) {
      return _personalizado ??
          Intervalo.doPeriodo(PeriodoFiltro.mes, hoje: hojeSemHora());
    }
    return Intervalo.doPeriodo(_periodo, hoje: _referencia);
  }

  Intervalo? _intervaloAnterior() {
    if (_periodo == PeriodoFiltro.todos) return null;
    if (_periodo == PeriodoFiltro.personalizado) {
      return _intervaloSelecionado()?.anteriorMesmoTamanho();
    }
    return Intervalo.doPeriodo(
      _periodo,
      hoje: Intervalo.deslocar(_periodo, _referencia, -1),
    );
  }

  Future<void> _carregar() async {
    try {
      final intervalo = _intervaloSelecionado();
      final lista = await BancoServicos.listarPorIntervalo(intervalo);
      final resumo = CalculadoraFinanceira.calcular(
        lista,
        intervalo: intervalo,
      );

      ResumoDashboard? anterior;
      final intervaloAnt = _intervaloAnterior();
      if (intervaloAnt != null) {
        final listaAnt = await BancoServicos.listarPorIntervalo(intervaloAnt);
        anterior = CalculadoraFinanceira.calcular(
          listaAnt,
          intervalo: intervaloAnt,
        );
      }

      final efetivo =
          intervalo ?? CalculadoraFinanceira.intervaloDosDados(lista);
      final serie = efetivo == null
          ? <PontoSerie>[]
          : CalculadoraFinanceira.serie(lista, efetivo);

      if (!mounted) return;
      setState(() {
        _servicos = lista;
        _resumo = resumo;
        _anterior = anterior;
        _serie = serie;
        _intervaloAtual = intervalo;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar relatórios: $e')),
      );
    }
  }

  Future<void> _escolherPeriodo(PeriodoFiltro p) async {
    if (p == PeriodoFiltro.personalizado) {
      final atual =
          _personalizado ??
          Intervalo.doPeriodo(PeriodoFiltro.mes, hoje: hojeSemHora())!;
      final escolhido = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
        initialDateRange: DateTimeRange(start: atual.inicio, end: atual.fim),
        helpText: 'Escolha o período',
        saveText: 'Aplicar',
      );
      if (escolhido == null) return;
      _personalizado = Intervalo(
        somenteData(escolhido.start),
        somenteData(escolhido.end),
      );
    }
    setState(() {
      _periodo = p;
      _referencia = hojeSemHora();
      _carregando = true;
    });
    _carregar();
  }

  void _mover(int passo) {
    setState(() {
      _referencia = Intervalo.deslocar(_periodo, _referencia, passo);
      _carregando = true;
    });
    _carregar();
  }

  bool get _navegavel =>
      _periodo != PeriodoFiltro.todos &&
      _periodo != PeriodoFiltro.personalizado;

  String get _rotulo => rotuloPeriodo(_periodo, _intervaloAtual);

  // ----------------------------------------------------------------------
  // Exportação
  // ----------------------------------------------------------------------

  String _textoRelatorio() => montarRelatorioTexto(
    rotuloPeriodo: _rotulo,
    resumo: _resumo!,
    intervalo: _intervaloAtual,
  );

  String get _nomeArquivoPdf {
    final base = _intervaloAtual == null
        ? 'completo'
        : '${chaveDia(_intervaloAtual!.inicio)}_a_${chaveDia(_intervaloAtual!.fim)}';
    return 'relatorio_lucro_certo_$base.pdf';
  }

  Future<void> _executarAcao(_AcaoRelatorio acao) async {
    if (_resumo == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      switch (acao) {
        case _AcaoRelatorio.copiar:
          await Clipboard.setData(ClipboardData(text: _textoRelatorio()));
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Resumo copiado para a área de transferência.'),
              ),
            );
        case _AcaoRelatorio.whatsapp:
          final ok = await abrirUrl(uriWhatsAppTexto(_textoRelatorio()));
          if (!ok) {
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Não foi possível abrir o WhatsApp.'),
              ),
            );
          }
        case _AcaoRelatorio.compartilharPdf:
          final bytes = await _gerarPdf();
          await compartilharPdf(bytes, _nomeArquivoPdf);
        case _AcaoRelatorio.visualizarPdf:
          final bytes = await _gerarPdf();
          await visualizarPdf(bytes, _nomeArquivoPdf);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Não foi possível exportar: $e')),
      );
    }
  }

  Future<Uint8List> _gerarPdf() => gerarRelatorioPdf(
    rotuloPeriodo: _rotulo,
    resumo: _resumo!,
    servicos: _servicos,
    intervalo: _intervaloAtual,
  );

  // ----------------------------------------------------------------------
  // Interface
  // ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          PopupMenuButton<_AcaoRelatorio>(
            tooltip: 'Exportar relatório',
            icon: const Icon(Icons.ios_share),
            enabled: _resumo != null && !_carregando,
            onSelected: _executarAcao,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _AcaoRelatorio.compartilharPdf,
                child: ListTile(
                  leading: Icon(Icons.picture_as_pdf_outlined),
                  title: Text('Compartilhar PDF'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _AcaoRelatorio.visualizarPdf,
                child: ListTile(
                  leading: Icon(Icons.print_outlined),
                  title: Text('Visualizar / imprimir PDF'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _AcaoRelatorio.whatsapp,
                child: ListTile(
                  leading: Icon(Icons.chat_outlined),
                  title: Text('Enviar resumo por WhatsApp'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _AcaoRelatorio.copiar,
                child: ListTile(
                  leading: Icon(Icons.content_copy_outlined),
                  title: Text('Copiar resumo'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const BotaoTema(),
        ],
      ),
      body: _resumo == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _seletorPeriodo(),
                const SizedBox(height: 8),
                _navegacaoPeriodo(),
                const SizedBox(height: 12),
                if (_carregando)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_resumo!.totalTarefas == 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: EstadoVazio(
                      icone: Icons.insights_outlined,
                      titulo: 'Sem dados neste período',
                      mensagem: 'Cadastre tarefas e conclua-as com valores para ver seus números aqui.',
                    ),
                  )
                else
                  ..._conteudo(),
              ],
            ),
    );
  }

  Widget _seletorPeriodo() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final p in PeriodoFiltro.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(nomePeriodo(p)),
                selected: _periodo == p,
                avatar: p == PeriodoFiltro.personalizado
                    ? const Icon(Icons.date_range, size: 18)
                    : null,
                onSelected: (_) => _escolherPeriodo(p),
              ),
            ),
        ],
      ),
    );
  }

  Widget _navegacaoPeriodo() {
    return Row(
      children: [
        if (_navegavel)
          IconButton(
            tooltip: 'Período anterior',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _mover(-1),
          ),
        Expanded(
          child: InkWell(
            onTap: _periodo == PeriodoFiltro.personalizado
                ? () => _escolherPeriodo(PeriodoFiltro.personalizado)
                : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _rotulo,
                textAlign: TextAlign.center,
                style: context.textos.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        if (_navegavel)
          IconButton(
            tooltip: 'Próximo período',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _mover(1),
          ),
      ],
    );
  }

  List<Widget> _conteudo() {
    final r = _resumo!;
    final sem = context.semantica;
    final cores = context.cores;
    final espaco = const SizedBox(height: 12);

    String ou(double? v) => v == null ? '-' : formatarMoeda(v);

    return [
      _cartaoLucro(r),
      espaco,
      LayoutBuilder(
        builder: (context, c) {
          final largura = (c.maxWidth - 10) / 2;
          Widget item(Widget w) => SizedBox(width: largura, child: w);
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              item(
                CartaoMetrica(
                  titulo: 'Recebido',
                  valor: formatarMoeda(r.caixaRealizado),
                  icone: Icons.south_west,
                  cor: sem.sucesso,
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'A receber',
                  valor: formatarMoeda(r.valorAReceber),
                  icone: Icons.schedule,
                  cor: sem.aviso,
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Gastos',
                  valor: formatarMoeda(r.gastosTotais),
                  icone: Icons.north_east,
                  cor: sem.perigo,
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Horas trabalhadas',
                  valor: formatarHoras(r.horasTotais),
                  icone: Icons.timer_outlined,
                  cor: sem.info,
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Lucro médio por dia',
                  valor: ou(r.lucroPorDia),
                  icone: Icons.calendar_today_outlined,
                  cor: cores.primary,
                  legenda: r.lucroPorDiaTrabalhado == null
                      ? null
                      : '${ou(r.lucroPorDiaTrabalhado)} por dia trabalhado',
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Lucro médio por hora',
                  valor: ou(r.lucroPorHora),
                  icone: Icons.hourglass_bottom,
                  cor: cores.primary,
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Ticket médio',
                  valor: ou(r.ticketMedio),
                  icone: Icons.receipt_long_outlined,
                  cor: sem.estudos,
                  legenda: 'por serviço com valor',
                ),
              ),
              item(
                CartaoMetrica(
                  titulo: 'Retorno sobre gastos',
                  valor: r.retornoSobreGasto == null
                      ? '-'
                      : '${r.retornoSobreGasto!.toStringAsFixed(1).replaceAll('.', ',')}x',
                  icone: Icons.percent,
                  cor: sem.geral,
                  legenda: 'lucro por R\$ 1 gasto',
                ),
              ),
            ],
          );
        },
      ),
      espaco,
      _secao(
        'Lucro ${_serie.isNotEmpty && _serie.first.mensal ? 'por mês' : 'por dia'}',
        _grafico(),
      ),
      espaco,
      _secao('Por categoria', _categorias()),
      espaco,
      _secao('Destaques', _destaques()),
      espaco,
      _secao('Produtividade', _produtividade()),
    ];
  }

  Widget _cartaoLucro(ResumoDashboard r) {
    final sem = context.semantica;
    final cores = context.cores;
    final positivo = r.lucroLiquido >= 0;
    final cor = positivo ? sem.sucesso : sem.perigo;

    final variacao = _anterior == null
        ? null
        : CalculadoraFinanceira.variacao(
            r.lucroLiquido,
            _anterior!.lucroLiquido,
          );

    Widget? selo;
    if (variacao != null) {
      final subiu = variacao >= 0;
      final corSelo = subiu ? sem.sucesso : sem.perigo;
      selo = Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: corSelo.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              subiu ? Icons.trending_up : Icons.trending_down,
              size: 16,
              color: corSelo,
            ),
            const SizedBox(width: 4),
            Text(
              '${subiu ? '+' : '-'}${formatarPercentual(variacao.abs())} vs. período anterior',
              style: context.textos.labelMedium?.copyWith(
                color: corSelo,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cor.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: cor.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lucro do período',
              style: context.textos.labelLarge?.copyWith(
                color: cores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatarMoeda(r.lucroLiquido),
                style: context.textos.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
            ),
            Text(
              'Recebido − gastos',
              style: context.textos.bodySmall?.copyWith(
                color: cores.onSurfaceVariant,
              ),
            ),
            if (r.valorAReceber > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Se receber tudo que falta: ${formatarMoeda(r.lucroPrevisto)}',
                style: context.textos.bodyMedium,
              ),
            ],
            if (selo != null) ...[const SizedBox(height: 10), selo],
          ],
        ),
      ),
    );
  }

  Widget _secao(String titulo, Widget conteudo) {
    final cores = context.cores;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cores.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: context.textos.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            conteudo,
          ],
        ),
      ),
    );
  }

  String _rotuloBarra(PontoSerie p) {
    if (p.mensal) return mesesAbreviados[p.inicio.month - 1];
    return '${p.inicio.day}';
  }

  Widget _grafico() {
    final temDados = _serie.any((p) => p.lucro != 0);
    if (!temDados) {
      return Text(
        'Nenhum valor recebido ou gasto neste período.',
        style: context.textos.bodyMedium?.copyWith(
          color: context.cores.onSurfaceVariant,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GraficoBarras(
          barras: [
            for (final p in _serie)
              BarraGrafico(rotulo: _rotuloBarra(p), valor: p.lucro),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Considera só o que já foi recebido, menos os gastos de cada dia.',
          style: context.textos.bodySmall?.copyWith(
            color: context.cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _categorias() {
    final r = _resumo!;
    final sem = context.semantica;
    final comReceita = r.porCategoria.where((c) => c.receita > 0).toList();
    if (comReceita.isEmpty) {
      return Text(
        'Nenhuma receita por categoria neste período.',
        style: context.textos.bodyMedium?.copyWith(
          color: context.cores.onSurfaceVariant,
        ),
      );
    }
    final total = comReceita.fold<double>(0, (s, c) => s + c.receita);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GraficoRosca(
          tamanho: 130,
          espessura: 20,
          fatias: [
            for (final c in comReceita)
              FatiaGrafico(
                rotulo: nomeCategoria(c.categoria),
                valor: c.receita,
                cor: corCategoria(sem, c.categoria),
              ),
          ],
          centro: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Receita', style: context.textos.labelSmall),
              FittedBox(
                child: Text(
                  formatarCompacto(total),
                  style: context.textos.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (final c in comReceita)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: corCategoria(sem, c.categoria),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${nomeCategoria(c.categoria)} (${formatarPercentual(c.receita / total)})',
                          style: context.textos.bodyMedium,
                        ),
                      ),
                      Text(
                        formatarMoeda(c.lucro),
                        style: context.textos.labelLarge?.copyWith(
                          color: c.lucro >= 0 ? sem.sucesso : sem.perigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'valor = lucro',
                  style: context.textos.labelSmall?.copyWith(
                    color: context.cores.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _destaques() {
    final r = _resumo!;
    final itens = <Widget>[];
    if (r.maisLucrativo != null) {
      itens.add(
        _destaque(
          icone: Icons.emoji_events_outlined,
          titulo: 'Mais lucrativo',
          desempenho: r.maisLucrativo!,
          detalhe: formatarMoeda(r.maisLucrativo!.lucro),
          cor: context.semantica.sucesso,
        ),
      );
    }
    if (r.menosLucrativo != null) {
      itens.add(
        _destaque(
          icone: Icons.trending_down,
          titulo: 'Menos lucrativo',
          desempenho: r.menosLucrativo!,
          detalhe: formatarMoeda(r.menosLucrativo!.lucro),
          cor: context.semantica.perigo,
        ),
      );
    }
    if (r.melhorPorHora != null) {
      itens.add(
        _destaque(
          icone: Icons.bolt,
          titulo: 'Melhor rendimento por hora',
          desempenho: r.melhorPorHora!,
          detalhe: '${formatarMoeda(r.melhorPorHora!.lucroPorHora!)}/h',
          cor: context.semantica.info,
        ),
      );
    }
    if (itens.isEmpty) {
      return Text(
        'Conclua serviços com valor cobrado para ver quais rendem mais.',
        style: context.textos.bodyMedium?.copyWith(
          color: context.cores.onSurfaceVariant,
        ),
      );
    }
    return Column(children: itens);
  }

  Widget _destaque({
    required IconData icone,
    required String titulo,
    required DesempenhoServico desempenho,
    required String detalhe,
    required Color cor,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => AcoesServico.abrirEdicao(context, desempenho.servico),
      leading: CircleAvatar(
        backgroundColor: cor.withValues(alpha: 0.16),
        child: Icon(icone, color: cor),
      ),
      title: Text(titulo, style: context.textos.labelMedium),
      subtitle: Text(
        desempenho.servico.titulo,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textos.titleSmall,
      ),
      trailing: Text(
        detalhe,
        style: context.textos.titleSmall?.copyWith(
          color: cor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _produtividade() {
    final r = _resumo!;
    final taxa = r.taxaConclusao / 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${r.concluidas} de ${r.totalTarefas} tarefas concluídas'),
            Text(
              '${r.taxaConclusao.toStringAsFixed(0)}%',
              style: context.textos.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: taxa.clamp(0.0, 1.0).toDouble(),
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 8),
        Text(
          '${r.pendentes} pendente(s)',
          style: context.textos.bodySmall?.copyWith(
            color: context.cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
