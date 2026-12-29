import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../state/editor_state.dart';

class ProjectStorage {
  ProjectStorage._(this._database);

  final Database _database;

  static Future<ProjectStorage> open() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final directory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}eVideo_editor',
    );
    await directory.create(recursive: true);

    final factory = _desktopDatabaseFactory();
    final database = await factory.openDatabase(
      '${directory.path}${Platform.pathSeparator}projects.sqlite',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE projects (id INTEGER PRIMARY KEY, snapshot TEXT NOT NULL)',
          );
        },
      ),
    );
    return ProjectStorage._(database);
  }

  static DatabaseFactory _desktopDatabaseFactory() {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      sqfliteFfiInit();
      return databaseFactoryFfi;
    }
    return databaseFactory;
  }

  Future<Map<String, Object?>?> load() async {
    final rows = await _database.query(
      'projects',
      columns: ['snapshot'],
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.single['snapshot']! as String);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Saved project data has an invalid format.');
    }
    return decoded;
  }

  Future<void> save(EditorState state) async {
    await _database.insert('projects', {
      'id': 1,
      'snapshot': jsonEncode(state.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> close() => _database.close();
}
