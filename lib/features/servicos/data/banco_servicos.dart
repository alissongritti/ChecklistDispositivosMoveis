import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/servico.dart';

class BancoServicos {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  static Future<Database> _initDatabase() async {
    final path = p.join(await getDatabasesPath(), 'servicos_v2.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE servicos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            cliente TEXT,
            categoria TEXT DEFAULT 'geral',
            valorCobrado REAL DEFAULT 0 CHECK (valorCobrado >= 0),
            valorGasto REAL DEFAULT 0 CHECK (valorGasto >= 0),
            horasTrabalhadas REAL DEFAULT 0,
            materiais TEXT,
            observacoes TEXT,
            anexoPath TEXT,
            dataAgendamento TEXT NOT NULL,
            dataPagamento TEXT,
            endereco TEXT,
            latitude REAL,
            longitude REAL,
            statusConclusao INTEGER DEFAULT 0 CHECK (statusConclusao IN (0, 1)),
            statusPagamento INTEGER DEFAULT 0 CHECK (statusPagamento IN (0, 1)),
            arquivado INTEGER DEFAULT 0 CHECK (arquivado IN (0, 1))
          )
        ''');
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
      },
    );
  }

  static Future<int> inserir(Servico servico) async {
    final db = await instance;
    return await db.insert('servicos', servico.toMap());
  }

  static Future<int> atualizar(Servico servico) async {
    final db = await instance;
    return await db.update(
      'servicos',
      servico.toMap(),
      where: 'id = ?',
      whereArgs: [servico.id],
    );
  }

  static Future<int> alternarArquivado(int id, bool arquivado) async {
    final db = await instance;
    return await db.update(
      'servicos',
      {'arquivado': arquivado ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> excluir(int id) async {
    final db = await instance;
    return await db.delete('servicos', where: 'id = ?', whereArgs: [id]);
  }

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
    return maps.map((m) => Servico.fromMap(m)).toList();
  }

  static Future<List<Servico>> listarArquivados() async {
    final db = await instance;
    final maps = await db.query(
      'servicos',
      where: 'arquivado = 1',
      orderBy: 'dataAgendamento DESC',
    );
    return maps.map((m) => Servico.fromMap(m)).toList();
  }

  static Future<List<Servico>> listarTodos() async {
    final db = await instance;
    final maps = await db.query('servicos', orderBy: 'dataAgendamento DESC');
    return maps.map((m) => Servico.fromMap(m)).toList();
  }
}
