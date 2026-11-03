import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/banco_servicos.dart';
import '../../models/servico.dart';

class TelaCadastro extends StatefulWidget {
  final Servico? servicoParaEdicao;

  const TelaCadastro({super.key, this.servicoParaEdicao});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();
  final _clienteController = TextEditingController();
  final _valorCobradoController = TextEditingController();
  final _valorGastoController = TextEditingController();
  final _horasController = TextEditingController();
  final _observacoesController = TextEditingController();
  final _anexoPathController = TextEditingController();

  String _categoriaSelecionada = 'profissional';
  DateTime _dataAgendamento = DateTime.now();

  // Flags para Divulgação Progressiva
  bool _mostrarContato = false;
  bool _mostrarValores = false;
  bool _mostrarObservacoes = false;
  bool _mostrarAnexo = false;

  @override
  void initState() {
    super.initState();
    if (widget.servicoParaEdicao != null) {
      final s = widget.servicoParaEdicao!;
      _tituloController.text = s.titulo;
      _clienteController.text = s.cliente ?? '';
      _categoriaSelecionada = s.categoria;
      _valorCobradoController.text =
          s.valorCobrado > 0 ? s.valorCobrado.toString() : '';
      _valorGastoController.text =
          s.valorGasto > 0 ? s.valorGasto.toString() : '';
      _horasController.text =
          s.horasTrabalhadas > 0 ? s.horasTrabalhadas.toString() : '';
      _observacoesController.text = s.observacoes ?? '';
      _anexoPathController.text = s.anexoPath ?? '';
      _dataAgendamento = s.dataAgendamento;

      // Blocos if envolvidos por chaves para satisfazer o linter
      if (s.cliente != null && s.cliente!.isNotEmpty) {
        _mostrarContato = true;
      }
      if (s.valorCobrado > 0 || s.valorGasto > 0 || s.horasTrabalhadas > 0) {
        _mostrarValores = true;
      }
      if (s.observacoes != null && s.observacoes!.isNotEmpty) {
        _mostrarObservacoes = true;
      }
      if (s.anexoPath != null && s.anexoPath!.isNotEmpty) {
        _mostrarAnexo = true;
      }
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _clienteController.dispose();
    _valorCobradoController.dispose();
    _valorGastoController.dispose();
    _horasController.dispose();
    _observacoesController.dispose();
    _anexoPathController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final servico = Servico(
      id: widget.servicoParaEdicao?.id,
      titulo: _tituloController.text.trim(),
      cliente: _mostrarContato && _clienteController.text.isNotEmpty
          ? _clienteController.text.trim()
          : null,
      categoria: _categoriaSelecionada,
      valorCobrado: _mostrarValores && _valorCobradoController.text.isNotEmpty
          ? double.tryParse(_valorCobradoController.text) ?? 0.0
          : 0.0,
      valorGasto: _mostrarValores && _valorGastoController.text.isNotEmpty
          ? double.tryParse(_valorGastoController.text) ?? 0.0
          : 0.0,
      horasTrabalhadas: _mostrarValores && _horasController.text.isNotEmpty
          ? double.tryParse(_horasController.text) ?? 0.0
          : 0.0,
      observacoes: _mostrarObservacoes && _observacoesController.text.isNotEmpty
          ? _observacoesController.text.trim()
          : null,
      anexoPath: _mostrarAnexo && _anexoPathController.text.isNotEmpty
          ? _anexoPathController.text.trim()
          : null,
      dataAgendamento: _dataAgendamento,
      statusConclusao: widget.servicoParaEdicao?.statusConclusao ?? false,
      statusPagamento: widget.servicoParaEdicao?.statusPagamento ?? false,
      arquivado: widget.servicoParaEdicao?.arquivado ?? false,
    );

    if (widget.servicoParaEdicao == null) {
      await BancoServicos.inserir(servico);
    } else {
      await BancoServicos.atualizar(servico);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataAgendamento,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dataAgendamento = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdicao = widget.servicoParaEdicao != null;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Editar Item' : 'Novo Item'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Campo Título (Obrigatório)
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título da Tarefa / Serviço *',
                  prefixIcon: Icon(Icons.edit),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Informe um título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Seletor de Categoria
              const Text('Categoria:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('💼 Profissional'),
                    selected: _categoriaSelecionada == 'profissional',
                    onSelected: (val) {
                      if (val) {
                        setState(() => _categoriaSelecionada = 'profissional');
                      }
                    },
                  ),
                  ChoiceChip(
                    label: const Text('📚 Estudos'),
                    selected: _categoriaSelecionada == 'estudos',
                    onSelected: (val) {
                      if (val) {
                        setState(() => _categoriaSelecionada = 'estudos');
                      }
                    },
                  ),
                  ChoiceChip(
                    label: const Text('👤 Pessoal'),
                    selected: _categoriaSelecionada == 'pessoal',
                    onSelected: (val) {
                      if (val) {
                        setState(() => _categoriaSelecionada = 'pessoal');
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Data de Agendamento
              InkWell(
                onTap: _selecionarData,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Data Agendada',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(dateFormat.format(_dataAgendamento)),
                ),
              ),
              const SizedBox(height: 24),

              // --- BARRA DE CHIPS DE AÇÃO (DIVULGAÇÃO PROGRESSIVA) ---
              const Text(
                'Adicionar detalhes opcionais:',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: Icon(_mostrarContato ? Icons.check : Icons.add,
                        size: 16),
                    label: const Text('Contato / Cliente'),
                    onPressed: () =>
                        setState(() => _mostrarContato = !_mostrarContato),
                  ),
                  ActionChip(
                    avatar: Icon(_mostrarValores ? Icons.check : Icons.add,
                        size: 16),
                    label: const Text('Valores / Financeiro'),
                    onPressed: () =>
                        setState(() => _mostrarValores = !_mostrarValores),
                  ),
                  ActionChip(
                    avatar: Icon(_mostrarObservacoes ? Icons.check : Icons.add,
                        size: 16),
                    label: const Text('Observações'),
                    onPressed: () => setState(
                        () => _mostrarObservacoes = !_mostrarObservacoes),
                  ),
                  ActionChip(
                    avatar:
                        Icon(_mostrarAnexo ? Icons.check : Icons.add, size: 16),
                    label: const Text('Anexo / Foto'),
                    onPressed: () =>
                        setState(() => _mostrarAnexo = !_mostrarAnexo),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- CAMPOS OPCIONAIS REVELADOS DINAMICAMENTE ---
              if (_mostrarContato) ...[
                TextFormField(
                  controller: _clienteController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Cliente / Contato',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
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
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Valor Cobrado (R\$)',
                          prefixIcon: Icon(Icons.attach_money),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _valorGastoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Gasto / Custo (R\$)',
                          prefixIcon: Icon(Icons.money_off),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _horasController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Horas Estimadas / Trabalhadas',
                    prefixIcon: Icon(Icons.timer),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_mostrarObservacoes) ...[
                TextFormField(
                  controller: _observacoesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Observações / Anotações',
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_mostrarAnexo) ...[
                TextFormField(
                  controller: _anexoPathController,
                  decoration: const InputDecoration(
                    labelText: 'Caminho do Anexo ou Imagem (Path)',
                    prefixIcon: Icon(Icons.attach_file),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Botão de Salvar
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _salvar,
                  icon: const Icon(Icons.save),
                  label:
                      const Text('Salvar Item', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
