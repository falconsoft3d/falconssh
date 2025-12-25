import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/server.dart';
import '../models/command.dart';
import '../models/history_entry.dart';
import '../models/scheduled_task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static Completer<Database>? _dbCompleter;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    if (_dbCompleter != null) return _dbCompleter!.future;
    
    _dbCompleter = Completer<Database>();
    try {
      final db = await _initDB('servers.db');
      _database = db;
      _dbCompleter!.complete(db);
      return db;
    } catch (e) {
      _dbCompleter!.completeError(e);
      final future = _dbCompleter!.future;
      _dbCompleter = null;
      return future;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    final db = await openDatabase(
      path,
      version: 10,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
    
    // Safety check: Ensure commands table exists even if migration failed
    await _verifyTables(db);
    
    return db;
  }

  Future<void> _verifyTables(Database db) async {
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name='commands'");
    if (tables.isEmpty) {
      await _createCommandsTable(db);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createCommandsTable(db);
    }
    if (oldVersion < 4) {
      await _createHistoryTable(db);
    }
    if (oldVersion < 5) {
      try {
        await db.execute('ALTER TABLE servers ADD COLUMN logsJson TEXT');
      } catch (e) {
        // Handle gracefully
      }
    }
    if (oldVersion < 6) {
      await _createScheduledTasksTable(db);
    }
    if (oldVersion < 7) {
      try {
        await db.execute('ALTER TABLE servers ADD COLUMN category TEXT');
      } catch (e) {
        // Handle gracefully
      }
    }
    if (oldVersion < 8) {
      try {
        await db.execute('ALTER TABLE servers ADD COLUMN diskInfo TEXT');
        await db.execute('ALTER TABLE servers ADD COLUMN ramInfo TEXT');
      } catch (e) {
        // Handle gracefully
      }
    }
    if (oldVersion < 9) {
      try {
        await db.execute('ALTER TABLE servers ADD COLUMN diskAvailable TEXT');
      } catch (e) {
        // Handle gracefully
      }
    }
    if (oldVersion < 10) {
      try {
        await db.execute('ALTER TABLE servers ADD COLUMN editableFilesJson TEXT');
      } catch (e) {
        // Handle gracefully
      }
    }
  }

  Future<void> _createScheduledTasksTable(Database db) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE IF NOT EXISTS scheduled_tasks (
        id $idType,
        serverId $intType,
        serverName $textType,
        command $textType,
        executionTime $textType,
        status $textType,
        result $textTypeNullable,
        createdAt $textType
      )
    ''');
  }

  Future<void> _createHistoryTable(Database db) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE IF NOT EXISTS history (
        id $idType,
        serverId $intType,
        serverName $textType,
        timestamp $textType
      )
    ''');
  }

  Future<void> _createCommandsTable(Database db) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
      CREATE TABLE IF NOT EXISTS commands (
        id $idType,
        name $textType,
        content $textType,
        isFavorite INTEGER DEFAULT 0,
        createdAt $textType
      )
    ''');
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE servers (
        id $idType,
        name $textType,
        host $textType,
        port $intType,
        username $textType,
        password $textTypeNullable,
        privateKey $textTypeNullable,
        isFavorite $intType,
        iconType $textType,
        iconColor $textType,
        isOnline $intType,
        description $textTypeNullable,
        logsJson $textTypeNullable,
        category $textTypeNullable,
        diskInfo $textTypeNullable,
        ramInfo $textTypeNullable,
        diskAvailable $textTypeNullable,
        editableFilesJson $textTypeNullable,
        createdAt $textType,
        updatedAt $textType
      )
    ''');

    await _createCommandsTable(db);
    await _createHistoryTable(db);
    await _createScheduledTasksTable(db);
  }

  // Create
  Future<Server> createServer(Server server) async {
    final db = await instance.database;
    final id = await db.insert('servers', server.toMap());
    return server.copyWith(id: id);
  }

  // Read all servers
  Future<List<Server>> getAllServers() async {
    final db = await instance.database;
    final result = await db.query(
      'servers',
      orderBy: 'isFavorite DESC, name ASC',
    );
    return result.map((map) => Server.fromMap(map)).toList();
  }

  // Read single server
  Future<Server?> getServer(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'servers',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Server.fromMap(maps.first);
    }
    return null;
  }

  // Read favorite servers
  Future<List<Server>> getFavoriteServers() async {
    final db = await instance.database;
    final result = await db.query(
      'servers',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
    return result.map((map) => Server.fromMap(map)).toList();
  }

  // Search servers
  Future<List<Server>> searchServers(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'servers',
      where: 'name LIKE ? OR host LIKE ? OR username LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'isFavorite DESC, name ASC',
    );
    return result.map((map) => Server.fromMap(map)).toList();
  }

  // Update
  Future<int> updateServer(Server server) async {
    final db = await instance.database;
    return db.update(
      'servers',
      server.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [server.id],
    );
  }

  // Delete
  Future<int> deleteServer(int id) async {
    final db = await instance.database;
    return await db.delete(
      'servers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Command Operations ---

  // Create
  Future<Command> createCommand(Command command) async {
    final db = await instance.database;
    final id = await db.insert('commands', command.toMap());
    return command.copyWith(id: id);
  }

  // Read all commands
  Future<List<Command>> getAllCommands() async {
    final db = await instance.database;
    final result = await db.query(
      'commands',
      orderBy: 'isFavorite DESC, createdAt DESC',
    );
    return result.map((map) => Command.fromMap(map)).toList();
  }

  // Update
  Future<int> updateCommand(Command command) async {
    final db = await instance.database;
    return db.update(
      'commands',
      command.toMap(),
      where: 'id = ?',
      whereArgs: [command.id],
    );
  }

  // Delete
  Future<int> deleteCommand(int id) async {
    final db = await instance.database;
    return await db.delete(
      'commands',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- History Operations ---
  
  Future<void> createHistoryEntry(HistoryEntry entry) async {
    final db = await instance.database;
    await db.insert('history', entry.toMap());
  }

  Future<List<HistoryEntry>> getAllHistory() async {
    final db = await instance.database;
    final result = await db.query('history', orderBy: 'timestamp DESC', limit: 50);
    return result.map((map) => HistoryEntry.fromMap(map)).toList();
  }

  Future<void> clearHistory() async {
    final db = await instance.database;
    await db.delete('history');
  }

  // Close database
  Future close() async {
    final db = await instance.database;
    db.close();
  }

  // --- Scheduled Task Operations ---

  Future<ScheduledTask> createScheduledTask(ScheduledTask task) async {
    final db = await instance.database;
    final id = await db.insert('scheduled_tasks', task.toMap());
    return task.copyWith(id: id);
  }

  Future<List<ScheduledTask>> getAllScheduledTasks() async {
    final db = await instance.database;
    final result = await db.query('scheduled_tasks', orderBy: 'executionTime ASC');
    return result.map((map) => ScheduledTask.fromMap(map)).toList();
  }

  Future<List<ScheduledTask>> getPendingScheduledTasks() async {
    final db = await instance.database;
    final result = await db.query(
      'scheduled_tasks',
      where: 'status = ?',
      whereArgs: ['pending'],
      orderBy: 'executionTime ASC',
    );
    return result.map((map) => ScheduledTask.fromMap(map)).toList();
  }

  Future<int> updateScheduledTask(ScheduledTask task) async {
    final db = await instance.database;
    return db.update(
      'scheduled_tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteScheduledTask(int id) async {
    final db = await instance.database;
    return await db.delete(
      'scheduled_tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearCompletedTasks() async {
    final db = await instance.database;
    await db.delete(
      'scheduled_tasks',
      where: 'status != ?',
      whereArgs: ['pending'],
    );
  }
}
