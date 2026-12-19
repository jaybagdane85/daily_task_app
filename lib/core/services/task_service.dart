import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sqflite/sqflite.dart';
import '../../data/models/task_model.dart';
import '../database/database_helper.dart';

class TaskService extends GetxService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static const _legacyKey = 'taskflow_tasks_v1';
  bool _migrated = false;

  Future<Database> get _db => _dbHelper.database;

  Future<void> _migrateLegacyIfNeeded() async {
    if (_migrated) return;
    _migrated = true;
    try {
      final box = GetStorage();
      final raw = box.read<List>(_legacyKey);
      if (raw == null || raw.isEmpty) return;

      final db = await _db;
      final batch = db.batch();
      for (final item in raw) {
        try {
          final map = Map<String, dynamic>.from(item as Map);
          final task = TaskModel.fromJson(map);
          if (task.id.isEmpty || task.userId.isEmpty) continue;
          batch.insert(
            DatabaseHelper.tableTasks,
            task.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        } catch (_) {
          // Skip corrupt legacy rows.
        }
      }
      await batch.commit(noResult: true);
      await box.remove(_legacyKey);
    } catch (_) {
      // Keep app usable if migration fails.
    }
  }

  Future<List<TaskModel>> getByUser(String userId) async {
    await _migrateLegacyIfNeeded();
    if (userId.isEmpty) return [];
    final db = await _db;
    final rows = await db.query(
      DatabaseHelper.tableTasks,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'due_date ASC, due_time ASC, created_at DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  Future<TaskModel?> getById(String id, String userId) async {
    await _migrateLegacyIfNeeded();
    final db = await _db;
    final rows = await db.query(
      DatabaseHelper.tableTasks,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TaskModel.fromMap(rows.first);
  }

  Future<void> insert(TaskModel task) async {
    await _migrateLegacyIfNeeded();
    final db = await _db;
    await db.insert(
      DatabaseHelper.tableTasks,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> update(TaskModel task) async {
    await _migrateLegacyIfNeeded();
    final db = await _db;
    return db.update(
      DatabaseHelper.tableTasks,
      task.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [task.id, task.userId],
    );
  }

  /// Insert or update while enforcing ownership.
  Future<void> save(TaskModel task) async {
    await _migrateLegacyIfNeeded();
    if (task.id.isEmpty || task.userId.isEmpty) {
      throw Exception('Task is missing id or user.');
    }
    final existing = await getById(task.id, task.userId);
    if (existing == null) {
      await insert(task);
    } else {
      final updated = await update(task);
      if (updated == 0) {
        throw Exception('Unable to update task.');
      }
    }
  }

  Future<int> delete(String id, String userId) async {
    await _migrateLegacyIfNeeded();
    final db = await _db;
    return db.delete(
      DatabaseHelper.tableTasks,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
