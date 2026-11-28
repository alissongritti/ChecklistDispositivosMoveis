// lib/features/servicos/models/servico.dart
import 'package:lucro_certo/core/utils/datas.dart';

class Servico {
  static const int prioridadeBaixa = 0;
  static const int prioridadeMedia = 1;
  static const int prioridadeAlta = 2;

  final int? id;
  final String titulo;
  final String? cliente;
  final String? telefone;
  final String categoria; // 'profissional', 'estudos', 'pessoal', 'geral'
  final double valorCobrado;
  final double valorGasto;
  final double horasTrabalhadas;
  final String? materiais;
  final String? observacoes;
  final String? anexoPath;
  final DateTime dataAgendamento;

  /// Horário opcional no formato 'HH:mm'.
  final String? horario;

  /// 0 = baixa, 1 = média, 2 = alta.
  final int prioridade;
  final DateTime? dataPagamento;
  final String? endereco;
  final double? latitude;
  final double? longitude;
  final bool statusConclusao;
  final bool statusPagamento;
  final bool arquivado;

  Servico({
    this.id,
    required this.titulo,
    this.cliente,
    this.telefone,
    this.categoria = 'geral',
    this.valorCobrado = 0.0,
    this.valorGasto = 0.0,
    this.horasTrabalhadas = 0.0,
    this.materiais,
    this.observacoes,
    this.anexoPath,
    required this.dataAgendamento,
    this.horario,
    this.prioridade = prioridadeMedia,
    this.dataPagamento,
    this.endereco,
    this.latitude,
    this.longitude,
    this.statusConclusao = false,
    this.statusPagamento = false,
    this.arquivado = false,
  });

  double get lucro => valorCobrado - valorGasto;

  /// Lucro por hora deste serviço; null quando não há horas informadas.
  double? get lucroPorHora =>
      horasTrabalhadas > 0 ? lucro / horasTrabalhadas : null;

  bool get temValores =>
      valorCobrado > 0 || valorGasto > 0 || horasTrabalhadas > 0;

  /// Pendente e com data anterior a hoje.
  bool estaAtrasado({DateTime? hoje}) =>
      !statusConclusao &&
      somenteData(dataAgendamento)
          .isBefore(somenteData(hoje ?? DateTime.now()));

  /// Concluído, com valor cobrado e ainda não pago.
  bool get aReceber => statusConclusao && !statusPagamento && valorCobrado > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'cliente': cliente,
      'telefone': telefone,
      'categoria': categoria,
      'valorCobrado': valorCobrado,
      'valorGasto': valorGasto,
      'horasTrabalhadas': horasTrabalhadas,
      'materiais': materiais,
      'observacoes': observacoes,
      'anexoPath': anexoPath,
      'dataAgendamento': dataAgendamento.toIso8601String(),
      'horario': horario,
      'prioridade': prioridade,
      'dataPagamento': dataPagamento?.toIso8601String(),
      'endereco': endereco,
      'latitude': latitude,
      'longitude': longitude,
      'statusConclusao': statusConclusao ? 1 : 0,
      'statusPagamento': statusPagamento ? 1 : 0,
      'arquivado': arquivado ? 1 : 0,
    };
  }

  factory Servico.fromMap(Map<String, dynamic> map) {
    return Servico(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      cliente: map['cliente'] as String?,
      telefone: map['telefone'] as String?,
      categoria: (map['categoria'] as String?) ?? 'geral',
      valorCobrado: (map['valorCobrado'] as num?)?.toDouble() ?? 0.0,
      valorGasto: (map['valorGasto'] as num?)?.toDouble() ?? 0.0,
      horasTrabalhadas: (map['horasTrabalhadas'] as num?)?.toDouble() ?? 0.0,
      materiais: map['materiais'] as String?,
      observacoes: map['observacoes'] as String?,
      anexoPath: map['anexoPath'] as String?,
      dataAgendamento: DateTime.parse(map['dataAgendamento'] as String),
      horario: map['horario'] as String?,
      prioridade: (map['prioridade'] as int?) ?? prioridadeMedia,
      dataPagamento: map['dataPagamento'] != null
          ? DateTime.parse(map['dataPagamento'] as String)
          : null,
      endereco: map['endereco'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      statusConclusao: ((map['statusConclusao'] as int?) ?? 0) == 1,
      statusPagamento: ((map['statusPagamento'] as int?) ?? 0) == 1,
      arquivado: ((map['arquivado'] as int?) ?? 0) == 1,
    );
  }

  /// Cópia com alterações. Como `null` significa "manter o valor atual", use
  /// os parâmetros `limpar...` para realmente apagar um campo opcional.
  Servico copyWith({
    int? id,
    String? titulo,
    String? cliente,
    String? telefone,
    String? categoria,
    double? valorCobrado,
    double? valorGasto,
    double? horasTrabalhadas,
    String? materiais,
    String? observacoes,
    String? anexoPath,
    DateTime? dataAgendamento,
    String? horario,
    int? prioridade,
    DateTime? dataPagamento,
    String? endereco,
    double? latitude,
    double? longitude,
    bool? statusConclusao,
    bool? statusPagamento,
    bool? arquivado,
    bool limparHorario = false,
    bool limparDataPagamento = false,
  }) {
    return Servico(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      cliente: cliente ?? this.cliente,
      telefone: telefone ?? this.telefone,
      categoria: categoria ?? this.categoria,
      valorCobrado: valorCobrado ?? this.valorCobrado,
      valorGasto: valorGasto ?? this.valorGasto,
      horasTrabalhadas: horasTrabalhadas ?? this.horasTrabalhadas,
      materiais: materiais ?? this.materiais,
      observacoes: observacoes ?? this.observacoes,
      anexoPath: anexoPath ?? this.anexoPath,
      dataAgendamento: dataAgendamento ?? this.dataAgendamento,
      horario: limparHorario ? null : (horario ?? this.horario),
      prioridade: prioridade ?? this.prioridade,
      dataPagamento: limparDataPagamento
          ? null
          : (dataPagamento ?? this.dataPagamento),
      endereco: endereco ?? this.endereco,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      statusConclusao: statusConclusao ?? this.statusConclusao,
      statusPagamento: statusPagamento ?? this.statusPagamento,
      arquivado: arquivado ?? this.arquivado,
    );
  }
}
