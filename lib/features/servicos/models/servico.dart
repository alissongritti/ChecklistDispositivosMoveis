class Servico {
  final int? id;
  final String titulo;
  final String? cliente;
  final String categoria; // 'profissional', 'estudos', 'pessoal', 'geral'
  final double valorCobrado;
  final double valorGasto;
  final double horasTrabalhadas;
  final String? materiais;
  final String? observacoes;
  final String? anexoPath;
  final DateTime dataAgendamento;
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
    this.categoria = 'geral',
    this.valorCobrado = 0.0,
    this.valorGasto = 0.0,
    this.horasTrabalhadas = 0.0,
    this.materiais,
    this.observacoes,
    this.anexoPath,
    required this.dataAgendamento,
    this.dataPagamento,
    this.endereco,
    this.latitude,
    this.longitude,
    this.statusConclusao = false,
    this.statusPagamento = false,
    this.arquivado = false,
  });

  double get lucro => valorCobrado - valorGasto;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'cliente': cliente,
      'categoria': categoria,
      'valorCobrado': valorCobrado,
      'valorGasto': valorGasto,
      'horasTrabalhadas': horasTrabalhadas,
      'materiais': materiais,
      'observacoes': observacoes,
      'anexoPath': anexoPath,
      'dataAgendamento': dataAgendamento.toIso8601String(),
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
      categoria: (map['categoria'] as String?) ?? 'geral',
      valorCobrado: (map['valorCobrado'] as num?)?.toDouble() ?? 0.0,
      valorGasto: (map['valorGasto'] as num?)?.toDouble() ?? 0.0,
      horasTrabalhadas: (map['horasTrabalhadas'] as num?)?.toDouble() ?? 0.0,
      materiais: map['materiais'] as String?,
      observacoes: map['observacoes'] as String?,
      anexoPath: map['anexoPath'] as String?,
      dataAgendamento: DateTime.parse(map['dataAgendamento'] as String),
      dataPagamento: map['dataPagamento'] != null
          ? DateTime.parse(map['dataPagamento'] as String)
          : null,
      endereco: map['endereco'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      statusConclusao: (map['statusConclusao'] as int) == 1,
      statusPagamento: (map['statusPagamento'] as int) == 1,
      arquivado: (map['arquivado'] as int? ?? 0) == 1,
    );
  }

  Servico copyWith({
    int? id,
    String? titulo,
    String? cliente,
    String? categoria,
    double? valorCobrado,
    double? valorGasto,
    double? horasTrabalhadas,
    String? materiais,
    String? observacoes,
    String? anexoPath,
    DateTime? dataAgendamento,
    DateTime? dataPagamento,
    String? endereco,
    double? latitude,
    double? longitude,
    bool? statusConclusao,
    bool? statusPagamento,
    bool? arquivado,
  }) {
    return Servico(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      cliente: cliente ?? this.cliente,
      categoria: categoria ?? this.categoria,
      valorCobrado: valorCobrado ?? this.valorCobrado,
      valorGasto: valorGasto ?? this.valorGasto,
      horasTrabalhadas: horasTrabalhadas ?? this.horasTrabalhadas,
      materiais: materiais ?? this.materiais,
      observacoes: observacoes ?? this.observacoes,
      anexoPath: anexoPath ?? this.anexoPath,
      dataAgendamento: dataAgendamento ?? this.dataAgendamento,
      dataPagamento: dataPagamento ?? this.dataPagamento,
      endereco: endereco ?? this.endereco,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      statusConclusao: statusConclusao ?? this.statusConclusao,
      statusPagamento: statusPagamento ?? this.statusPagamento,
      arquivado: arquivado ?? this.arquivado,
    );
  }
}
