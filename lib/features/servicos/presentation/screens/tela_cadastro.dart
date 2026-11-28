import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/utils/datas.dart';
import 'package:lucro_certo/core/utils/formatador_decimal.dart';
import 'package:lucro_certo/core/utils/links.dart';
import 'package:lucro_certo/core/utils/numeros.dart';

import '../../data/banco_servicos.dart';
import '../../models/servico.dart';
import '../categorias.dart';
import '../formatadores.dart';

class TelaCadastro extends StatefulWidget {
  final Servico? servicoParaEdicao;

  /// Data pré-selecionada ao criar (ex.: o dia aberto na Agenda).
  final DateTime? dataInicial;

  const TelaCadastro({super.key, this.servicoParaEdicao, this.dataInicial});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();
  final _clienteController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _valorCobradoController = TextEditingController();
  final _valorGastoController = TextEditingController();
  final _horasController = TextEditingController();
  final _observacoesController = TextEditingController();
  final _anexoPathController = TextEditingController();

  String _categoria = 'profissional';
  DateTime _data = hojeSemHora();
  TimeOfDay? _horario;
  int _prioridade = Servico.prioridadeMedia;
  bool _concluido = false;
  bool _pago = false;
  DateTime? _dataPagamento;

  // Divulgação progressiva: só mostra os blocos opcionais que o usuário abrir.
  bool _mostrarContato = false;
  bool _mostrarEndereco = false;
  bool _mostrarValores = false;
  bool _mostrarObservacoes = false;
  bool _mostrarAnexo = false;

  bool _salvando = false;

  bool get _edicao => widget.servicoParaEdicao != null;

  @override
  void initState() {
    super.initState();
    final s = widget.servicoParaEdicao;
    if (s == null) {
      if (widget.dataInicial != null) _data = somenteData(widget.dataInicial!);
      return;
    }

    _tituloController.text = s.titulo;
    _clienteController.text = s.cliente ?? '';
    _telefoneController.text = s.telefone ?? '';
    _enderecoController.text = s.endereco ?? '';
    _categoria = s.categoria.toLowerCase();
    _valorCobradoController.text = numeroParaCampo(s.valorCobrado);
    _valorGastoController.text = numeroParaCampo(s.valorGasto);
    _horasController.text = numeroParaCampo(s.horasTrabalhadas);
    _observacoesController.text = s.observacoes ?? '';
    _anexoPathController.text = s.anexoPath ?? '';
    _data = somenteData(s.dataAgendamento);
    _prioridade = s.prioridade;
    _concluido = s.statusConclusao;
    _pago = s.statusPagamento;
    _dataPagamento = s.dataPagamento;

    if (s.horario != null && s.horario!.contains(':')) {
      final partes = s.horario!.split(':');
      final h = int.tryParse(partes[0]);
      final m = int.tryParse(partes[1]);
      if (h != null && m != null) _horario = TimeOfDay(hour: h, minute: m);
    }

    _mostrarContato =
        (s.cliente?.isNotEmpty ?? false) || (s.telefone?.isNotEmpty ?? false);
    _mostrarEndereco = s.endereco?.isNotEmpty ?? false;
    _mostrarValores = s.temValores || s.statusPagamento;
    _mostrarObservacoes = s.observacoes?.isNotEmpty ?? false;
    _mostrarAnexo = s.anexoPath?.isNotEmpty ?? false;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _clienteController.dispose();
    _telefoneController.dispose();
    _enderecoController.dispose();
    _valorCobradoController.dispose();
    _valorGastoController.dispose();
    _horasController.dispose();
    _observacoesController.dispose();
    _anexoPathController.dispose();
    super.dispose();
  }

  String? _textoOuNulo(bool visivel, TextEditingController c) =>
      visivel && c.text.trim().isNotEmpty ? c.text.trim() : null;

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    final original = widget.servicoParaEdicao;
    final cobrado = _mostrarValores
        ? (parseDecimal(_valorCobradoController.text) ?? 0.0)
        : 0.0;
    final pago = _mostrarValores && _pago && cobrado > 0;
    final endereco = _textoOuNulo(_mostrarEndereco, _enderecoController);
    // Se o endereço mudou, as coordenadas antigas deixam de valer.
    final manterCoordenadas = original != null && original.endereco == endereco;

    final servico = Servico(
      id: original?.id,
      titulo: _tituloController.text.trim(),
      cliente: _textoOuNulo(_mostrarContato, _clienteController),
      telefone: _textoOuNulo(_mostrarContato, _telefoneController),
      categoria: _categoria,
      valorCobrado: cobrado,
      valorGasto: _mostrarValores
          ? (parseDecimal(_valorGastoController.text) ?? 0.0)
          : 0.0,
      horasTrabalhadas: _mostrarValores
          ? (parseDecimal(_horasController.text) ?? 0.0)
          : 0.0,
      // Campos que não têm tela de edição (ainda) são preservados.
      materiais: original?.materiais,
      observacoes: _textoOuNulo(_mostrarObservacoes, _observacoesController),
      anexoPath: _textoOuNulo(_mostrarAnexo, _anexoPathController),
      dataAgendamento: _data,
      horario: _horario == null
          ? null
          : formatarHorario(_horario!.hour, _horario!.minute),
      prioridade: _prioridade,
      dataPagamento: pago ? (_dataPagamento ?? DateTime.now()) : null,
      endereco: endereco,
      latitude: manterCoordenadas ? original?.latitude : null,
      longitude: manterCoordenadas ? original?.longitude : null,
      statusConclusao: _concluido,
      statusPagamento: pago,
      arquivado: original?.arquivado ?? false,
    );

    try {
      if (original == null) {
        await BancoServicos.inserir(servico);
      } else {
        await BancoServicos.atualizar(servico);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      _aviso('Não foi possível salvar: $e');
    }
  }

  void _aviso(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _selecionarData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) setState(() => _data = somenteData(escolhida));
  }

  Future<void> _selecionarHorario() async {
    final escolhido = await showTimePicker(
      context: context,
      initialTime: _horario ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (escolhido != null) setState(() => _horario = escolhido);
  }

  Future<void> _selecionarDataPagamento() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataPagamento ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) setState(() => _dataPagamento = escolhida);
  }

  Future<void> _escolherContato() async {
    try {
      final permitido = await FlutterContacts.requestPermission(readonly: true);
      if (!permitido) {
        _aviso('Permissão de contatos negada.');
        return;
      }
      final contato = await FlutterContacts.openExternalPick();
      if (contato == null || !mounted) return;
      setState(() {
        _clienteController.text = contato.displayName;
        if (contato.phones.isNotEmpty) {
          _telefoneController.text = contato.phones.first.number;
        }
      });
    } catch (_) {
      if (mounted) _aviso('Não foi possível abrir os contatos.');
    }
  }

  Future<void> _abrir(Uri uri, String erro) async {
    if (!await abrirUrl(uri) && mounted) _aviso(erro);
  }

  Future<void> _duplicar() async {
    final s = widget.servicoParaEdicao!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await BancoServicos.inserir(
      Servico(
        titulo: s.titulo,
        cliente: s.cliente,
        telefone: s.telefone,
        categoria: s.categoria,
        valorCobrado: s.valorCobrado,
        valorGasto: s.valorGasto,
        horasTrabalhadas: s.horasTrabalhadas,
        materiais: s.materiais,
        observacoes: s.observacoes,
        dataAgendamento: s.dataAgendamento,
        horario: s.horario,
        prioridade: s.prioridade,
        endereco: s.endereco,
      ),
    );
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Tarefa duplicada (como pendente e não paga).'),
      ),
    );
  }

  Future<void> _excluir() async {
    final s = widget.servicoParaEdicao!;
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir tarefa?'),
        content: Text('"${s.titulo}" será removida.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.cores.error,
              foregroundColor: ctx.cores.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await BancoServicos.excluir(s.id!);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${s.titulo}" foi excluída.'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => BancoServicos.inserir(s),
        ),
      ),
    );
  }

  InputDecoration _campo(String rotulo, IconData icone, {String? ajuda}) =>
      InputDecoration(
        labelText: rotulo,
        helperText: ajuda,
        prefixIcon: Icon(icone),
        border: const OutlineInputBorder(),
      );

  Widget _chipSecao(String rotulo, bool ativo, VoidCallback aoTocar) {
    return ActionChip(
      avatar: Icon(ativo ? Icons.check : Icons.add, size: 16),
      label: Text(rotulo),
      onPressed: aoTocar,
    );
  }

  Widget _titulo(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      texto,
      style: context.textos.titleSmall?.copyWith(fontWeight: FontWeight.bold),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final sem = context.semantica;
    final cobrado = parseDecimal(_valorCobradoController.text) ?? 0;
    final gasto = parseDecimal(_valorGastoController.text) ?? 0;
    final lucro = cobrado - gasto;

    return Scaffold(
      appBar: AppBar(
        title: Text(_edicao ? 'Editar tarefa' : 'Nova tarefa'),
        actions: [
          if (_edicao)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'duplicar') _duplicar();
                if (v == 'excluir') _excluir();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'duplicar',
                  child: ListTile(
                    leading: Icon(Icons.copy_outlined),
                    title: Text('Duplicar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'excluir',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Excluir'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _tituloController,
                autofocus: !_edicao,
                textCapitalization: TextCapitalization.sentences,
                decoration: _campo(
                  'Título da tarefa / serviço *',
                  Icons.edit_outlined,
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Informe um título'
                    : null,
              ),
              const SizedBox(height: 20),

              _titulo('Categoria'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final chave in chavesCategorias)
                    ChoiceChip(
                      avatar: Icon(
                        iconeCategoria(chave),
                        size: 18,
                        color: corCategoria(sem, chave),
                      ),
                      label: Text(nomeCategoria(chave)),
                      selected: _categoria == chave,
                      onSelected: (v) {
                        if (v) setState(() => _categoria = chave);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selecionarData,
                      child: InputDecorator(
                        decoration: _campo(
                          'Data',
                          Icons.calendar_today_outlined,
                        ),
                        child: Text(formatoData.format(_data)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _selecionarHorario,
                      child: InputDecorator(
                        decoration: _campo('Horário (opcional)', Icons.schedule)
                            .copyWith(
                              suffixIcon: _horario == null
                                  ? null
                                  : IconButton(
                                      tooltip: 'Remover horário',
                                      icon: const Icon(Icons.close),
                                      onPressed: () =>
                                          setState(() => _horario = null),
                                    ),
                            ),
                        child: Text(
                          _horario == null
                              ? 'Sem horário'
                              : formatarHorario(
                                  _horario!.hour,
                                  _horario!.minute,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _titulo('Prioridade'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: Servico.prioridadeBaixa,
                      label: Text('Baixa'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: Servico.prioridadeMedia,
                      label: Text('Média'),
                      icon: Icon(Icons.remove),
                    ),
                    ButtonSegment(
                      value: Servico.prioridadeAlta,
                      label: Text('Alta'),
                      icon: Icon(Icons.flag_outlined),
                    ),
                  ],
                  selected: {_prioridade},
                  onSelectionChanged: (s) =>
                      setState(() => _prioridade = s.first),
                ),
              ),
              const SizedBox(height: 20),

              _titulo('Situação'),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                color: cores.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: cores.outlineVariant),
                ),
                child: SwitchListTile(
                  title: const Text('Concluída'),
                  subtitle: const Text(
                    'Só tarefas concluídas entram nos relatórios de horas e ranking',
                  ),
                  value: _concluido,
                  onChanged: (v) => setState(() => _concluido = v),
                ),
              ),
              const SizedBox(height: 20),

              _titulo('Adicionar detalhes opcionais'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _chipSecao(
                    'Cliente / Contato',
                    _mostrarContato,
                    () => setState(() => _mostrarContato = !_mostrarContato),
                  ),
                  _chipSecao(
                    'Valores / Financeiro',
                    _mostrarValores,
                    () => setState(() => _mostrarValores = !_mostrarValores),
                  ),
                  _chipSecao(
                    'Endereço',
                    _mostrarEndereco,
                    () => setState(() => _mostrarEndereco = !_mostrarEndereco),
                  ),
                  _chipSecao(
                    'Observações',
                    _mostrarObservacoes,
                    () => setState(
                      () => _mostrarObservacoes = !_mostrarObservacoes,
                    ),
                  ),
                  _chipSecao(
                    'Anexo',
                    _mostrarAnexo,
                    () => setState(() => _mostrarAnexo = !_mostrarAnexo),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_mostrarContato) ...[
                TextFormField(
                  controller: _clienteController,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      _campo(
                        'Nome do cliente / contato',
                        Icons.person_outline,
                      ).copyWith(
                        suffixIcon: IconButton(
                          tooltip: 'Escolher dos contatos',
                          icon: const Icon(Icons.contacts_outlined),
                          onPressed: _escolherContato,
                        ),
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() {}),
                  decoration: _campo('Telefone', Icons.phone_outlined),
                ),
                if (_telefoneController.text.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _abrir(
                            uriLigar(_telefoneController.text),
                            'Não foi possível abrir o discador.',
                          ),
                          icon: const Icon(Icons.call_outlined),
                          label: const Text('Ligar'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _abrir(
                            uriWhatsApp(_telefoneController.text),
                            'Não foi possível abrir o WhatsApp.',
                          ),
                          icon: const Icon(Icons.chat_outlined),
                          label: const Text('WhatsApp'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
              ],

              if (_mostrarEndereco) ...[
                TextFormField(
                  controller: _enderecoController,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: _campo(
                    'Endereço do serviço',
                    Icons.place_outlined,
                  ),
                ),
                if (_enderecoController.text.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _abrir(
                          uriMapa(_enderecoController.text.trim()),
                          'Não foi possível abrir o mapa.',
                        ),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Abrir no mapa'),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],

              if (_mostrarValores) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _valorCobradoController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [FormatadorDecimal()],
                        onChanged: (_) => setState(() {}),
                        decoration: _campo(
                          'Valor cobrado (R\$)',
                          Icons.payments_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _valorGastoController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [FormatadorDecimal()],
                        onChanged: (_) => setState(() {}),
                        decoration: _campo(
                          'Gasto / custo (R\$)',
                          Icons.money_off,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _horasController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [FormatadorDecimal()],
                  decoration: _campo(
                    'Horas estimadas / trabalhadas',
                    Icons.timer_outlined,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pagamento recebido'),
                  value: _pago,
                  onChanged: (v) => setState(() {
                    _pago = v;
                    if (v) _dataPagamento ??= DateTime.now();
                  }),
                ),
                if (_pago)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_available_outlined),
                    title: Text(
                      'Recebido em ${formatoData.format(_dataPagamento ?? DateTime.now())}',
                    ),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: _selecionarDataPagamento,
                  ),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (lucro >= 0 ? sem.sucesso : sem.perigo).withValues(
                      alpha: 0.12,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        lucro >= 0 ? Icons.trending_up : Icons.trending_down,
                        color: lucro >= 0 ? sem.sucesso : sem.perigo,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Lucro estimado: ${formatarMoeda(lucro)}',
                        style: context.textos.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: lucro >= 0 ? sem.sucesso : sem.perigo,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_mostrarObservacoes) ...[
                TextFormField(
                  controller: _observacoesController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _campo('Observações / anotações', Icons.notes),
                ),
                const SizedBox(height: 16),
              ],

              if (_mostrarAnexo) ...[
                TextFormField(
                  controller: _anexoPathController,
                  decoration: _campo(
                    'Caminho do anexo ou imagem',
                    Icons.attach_file,
                    ajuda: 'Seleção de arquivo/foto ainda não implementada',
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _edicao ? 'Salvar alterações' : 'Salvar tarefa',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
