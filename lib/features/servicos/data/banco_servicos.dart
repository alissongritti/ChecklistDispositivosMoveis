import 'package:flutter/foundation.dart';
import 'package:lucro_certo/core/utils/datas.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/periodo.dart';
import '../models/resumo_dia.dart';
import '../models/servico.dart';

class BancoServicos {
  static Database? _db;

  /// Sobe a cada alteração no banco (inserir, atualizar, excluir...).
  /// As telas escutam este contador para se recarregar sozinhas, então uma
  /// edição feita na Agenda já aparece em Tarefas e Relatórios.
  static final ValueNotifier<int> alteracoes = ValueNotifier<int>(0);

  static void _notificar() => alteracoes.value++;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  static const String _colunasV3 = '''
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            cliente TEXT,
            telefone TEXT,
            categoria TEXT DEFAULT 'geral',
            valorCobrado REAL DEFAULT 0 CHECK (valorCobrado >= 0),
            valorGasto REAL DEFAULT 0 CHECK (valorGasto >= 0),
            horasTrabalhadas REAL DEFAULT 0,
            materiais TEXT,
            observacoes TEXT,
            anexoPath TEXT,
            dataAgendamento TEXT NOT NULL,
            horario TEXT,
            prioridade INTEGER DEFAULT 1,
            dataPagamento TEXT,
            endereco TEXT,
            latitude REAL,
            longitude REAL,
            statusConclusao INTEGER DEFAULT 0 CHECK (statusConclusao IN (0, 1)),
            statusPagamento INTEGER DEFAULT 0 CHECK (statusPagamento IN (0, 1)),
            arquivado INTEGER DEFAULT 0 CHECK (arquivado IN (0, 1))
  ''';

  static Future<void> _criarIndices(DatabaseExecutor db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_servicos_data ON servicos(dataAgendamento)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_servicos_arquivado ON servicos(arquivado)',
    );
  }

  static Future<Database> _initDatabase() async {
    final path = p.join(await getDatabasesPath(), 'servicos_v2.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE servicos ($_colunasV3)');
        await _criarIndices(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE servicos ADD COLUMN categoria TEXT DEFAULT 'geral'",
          );
          await db.execute("ALTER TABLE servicos ADD COLUMN observacoes TEXT");
          await db.execute("ALTER TABLE servicos ADD COLUMN anexoPath TEXT");
          await db.execute(
            "ALTER TABLE servicos ADD COLUMN arquivado INTEGER DEFAULT 0",
          );
        }
        if (oldVersion < 3) {
          // Novos campos: prioridade, horário e telefone do cliente.
          // Os registros antigos ficam com prioridade média (1).
          await db.execute(
            "ALTER TABLE servicos ADD COLUMN prioridade INTEGER DEFAULT 1",
          );
          await db.execute("ALTER TABLE servicos ADD COLUMN horario TEXT");
          await db.execute("ALTER TABLE servicos ADD COLUMN telefone TEXT");
          await _criarIndices(db);
        }
      },
    );
  }

  // ----------------------------------------------------------------------
  // Escrita
  // ----------------------------------------------------------------------

  static Future<int> inserir(Servico servico) async {
    final db = await instance;
    // `replace` permite o "Desfazer" de uma exclusão reutilizando o mesmo id.
    final id = await db.insert(
      'servicos',
      servico.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notificar();
    return id;
  }

  static Future<int> atualizar(Servico servico) async {
    final db = await instance;
    final n = await db.update(
      'servicos',
      servico.toMap(),
      where: 'id = ?',
      whereArgs: [servico.id],
    );
    _notificar();
    return n;
  }

  static Future<int> alternarArquivado(int id, bool arquivado) async {
    final db = await instance;
    final n = await db.update(
      'servicos',
      {'arquivado': arquivado ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    _notificar();
    return n;
  }

  static Future<int> excluir(int id) async {
    final db = await instance;
    final n = await db.delete('servicos', where: 'id = ?', whereArgs: [id]);
    _notificar();
    return n;
  }

  /// Apaga TODOS os registros (usado em Ajustes, com confirmação).
  static Future<void> excluirTudo() async {
    final db = await instance;
    await db.delete('servicos');
    _notificar();
  }

  // ----------------------------------------------------------------------
  // Leitura
  // ----------------------------------------------------------------------

  static List<Servico> _mapear(List<Map<String, Object?>> linhas) =>
      linhas.map((m) => Servico.fromMap(m)).toList();

  static Future<List<Servico>> listarAtivos({String? categoria}) async {
    final db = await instance;
    String whereClause = 'arquivado = 0';
    List<dynamic> args = [];

    if (categoria != null && categoria.toLowerCase() != 'todas') {
      whereClause += ' AND LOWER(categoria) = ?';
      args.add(categoria.toLowerCase());
    }

    final maps = await db.query(
      'servicos',
      where: whereClause,
      whereArgs: args,
      orderBy: 'dataAgendamento DESC',
    );
    return _mapear(maps);
  }

  static Future<List<Servico>> listarArquivados() async {
    final db = await instance;
    final maps = await db.query(
      'servicos',
      where: 'arquivado = 1',
      orderBy: 'dataAgendamento DESC',
    );
    return _mapear(maps);
  }

  static Future<List<Servico>> listarTodos() async {
    final db = await instance;
    final maps = await db.query('servicos', orderBy: 'dataAgendamento DESC');
    return _mapear(maps);
  }

  /// Serviços (inclusive arquivados: arquivar organiza a lista, mas não deve
  /// sumir com o dinheiro dos relatórios) dentro de [intervalo].
  /// Com [intervalo] nulo devolve tudo.
  ///
  /// A data é comparada pelos 10 primeiros caracteres ('YYYY-MM-DD') do texto
  /// gravado, então não importa se a tarefa tem horário junto da data.
  static Future<List<Servico>> listarPorIntervalo(Intervalo? intervalo) async {
    final db = await instance;
    if (intervalo == null) return listarTodos();
    final maps = await db.query(
      'servicos',
      where: 'substr(dataAgendamento, 1, 10) BETWEEN ? AND ?',
      whereArgs: [intervalo.inicioIso, intervalo.fimIso],
      orderBy: 'dataAgendamento DESC',
    );
    return _mapear(maps);
  }

  /// Tarefas (não arquivadas) de um dia: pendentes primeiro; depois por
  /// horário (sem horário vai para o fim), prioridade alta antes.
  static Future<List<Servico>> listarPorDia(DateTime dia) async {
    final db = await instance;
    final maps = await db.query(
      'servicos',
      where: 'arquivado = 0 AND substr(dataAgendamento, 1, 10) = ?',
      whereArgs: [chaveDia(dia)],
      orderBy: "statusConclusao ASC, CASE WHEN horario IS NULL OR horario = '' THEN 1 ELSE 0 END, horario ASC, prioridade DESC, id ASC",
    );
    return _mapear(maps);
  }

  /// Para os pontinhos do calendário: dia ('YYYY-MM-DD') -> total e concluídas.
  static Future<Map<String, ResumoDia>> resumoPorDia(
    Intervalo intervalo,
  ) async {
    final db = await instance;
    final linhas = await db.rawQuery(
      '''
      SELECT substr(dataAgendamento, 1, 10) AS dia,
             COUNT(*) AS total,
             SUM(statusConclusao) AS feitas
      FROM servicos
      WHERE arquivado = 0
        AND substr(dataAgendamento, 1, 10) BETWEEN ? AND ?
      GROUP BY dia
      ''',
      [intervalo.inicioIso, intervalo.fimIso],
    );
    return {
      for (final l in linhas)
        l['dia'] as String: ResumoDia(
          total: (l['total'] as num).toInt(),
          concluidas: ((l['feitas'] as num?) ?? 0).toInt(),
        ),
    };
  }
}
