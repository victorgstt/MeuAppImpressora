import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('metal_nobre_mvp.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orcamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT NOT NULL,
        data_hora TEXT NOT NULL,
        valor_total REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE itens_orcamento (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orcamento_id INTEGER NOT NULL,
        material TEXT NOT NULL,
        peso_kg REAL NOT NULL,
        preco_kg REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (orcamento_id) REFERENCES orcamentos (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> salvarOrcamento(
    String cliente,
    double total,
    List> itens,
  ) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final orcamentoId = await txn.insert('orcamentos', {
        'cliente': cliente.trim().isEmpty ? 'Cliente Avulso' : cliente.trim(),
        'data_hora': DateTime.now().toIso8601String(),
        'valor_total': total,
      });

      for (final item in itens) {
        await txn.insert('itens_orcamento', {
          'orcamento_id': orcamentoId,
          'material': item['material'],
          'peso_kg': item['peso_kg'],
          'preco_kg': item['preco_kg'],
          'subtotal': item['subtotal'],
        });
      }
      return orcamentoId;
    });
  }

  Future<List>> listarOrcamentos() async {
    final db = await instance.database;
    return await db.query('orcamentos', orderBy: 'id DESC');
  }

  Future<List>> buscarOrcamentosPorCliente(String termo) async {
    final db = await instance.database;
    return await db.query(
      'orcamentos',
      where: 'cliente LIKE ?',
      whereArgs: ['%${termo.trim()}%'],
      orderBy: 'id DESC',
    );
  }

  Future<void> excluirOrcamento(int id) async {
    final db = await instance.database;
    await db.delete('orcamentos', where: 'id = ?', whereArgs: [id]);
  }
}