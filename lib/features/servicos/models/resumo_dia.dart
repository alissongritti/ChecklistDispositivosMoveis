// lib/features/servicos/models/resumo_dia.dart

/// Quantas tarefas existem em um dia e quantas já foram concluídas.
/// Usado para os pontinhos do calendário da Agenda.
class ResumoDia {
  final int total;
  final int concluidas;

  const ResumoDia({required this.total, required this.concluidas});

  bool get tudoConcluido => total > 0 && concluidas >= total;
  int get pendentes => total - concluidas;
}
