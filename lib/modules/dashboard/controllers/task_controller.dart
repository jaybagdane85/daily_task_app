import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/task_service.dart';
import '../../../data/models/task_model.dart';

class TaskController extends GetxController {
  final TaskService _svc = Get.find<TaskService>();
  final AuthService _auth = Get.find<AuthService>();

  final tasks = <TaskModel>[].obs;
  final displayName = ''.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  final searchQuery = ''.obs;
  final filter = 'All'.obs;
  final sortBy = 'Due date'.obs;

  String userId = '';

  static final priorities = ['Low', 'Medium', 'High'];
  static final categories = [
    'Personal',
    'Work',
    'Study',
    'Shopping',
    'Health',
    'Other',
  ];
  static final filters = [
    'All',
    'Pending',
    'Completed',
    'Today',
    'Upcoming',
    'Overdue',
  ];
  static final sortOptions = [
    'Due date',
    'Priority',
    'Title',
    'Created',
  ];

  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((e) => e.isCompleted).length;
  int get pendingTasks => totalTasks - completedTasks;
  int get todayCount => todayTasks.length;
  int get upcomingCount =>
      tasks.where((t) => !t.isCompleted && t.dueDate.compareTo(_todayKey) > 0).length;
  int get overdueCount =>
      tasks.where((t) => !t.isCompleted && t.dueDate.compareTo(_todayKey) < 0).length;

  List<TaskModel> get todayTasks =>
      tasks.where((t) => t.dueDate == _todayKey).toList();

  /// Pending tasks for the Home "Ongoing" carousel.
  List<TaskModel> get ongoingTasks {
    final list = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) {
        final d = a.dueDate.compareTo(b.dueDate);
        if (d != 0) return d;
        return a.dueTime.compareTo(b.dueTime);
      });
    return list;
  }

  /// Recently created / completed activity for Home list.
  List<TaskModel> get recentActivity {
    final list = tasks.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(8).toList();
  }

  double progressOf(TaskModel t) {
    if (t.isCompleted) return 1;
    final today = _todayKey;
    if (t.dueDate.compareTo(today) < 0) return 0.85;
    if (t.dueDate == today) return 0.55;
    if (t.priority == 'High') return 0.4;
    if (t.priority == 'Medium') return 0.28;
    return 0.18;
  }

  List<TaskModel> get filteredTasks {
    final q = searchQuery.value.trim().toLowerCase();
    final f = filter.value;
    final today = _todayKey;

    var list = tasks.where((t) {
      switch (f) {
        case 'Pending':
          if (t.isCompleted) return false;
          break;
        case 'Completed':
          if (!t.isCompleted) return false;
          break;
        case 'Today':
          if (t.dueDate != today) return false;
          break;
        case 'Upcoming':
          if (t.isCompleted || t.dueDate.compareTo(today) <= 0) return false;
          break;
        case 'Overdue':
          if (t.isCompleted || t.dueDate.compareTo(today) >= 0) return false;
          break;
      }
      if (q.isEmpty) return true;
      final haystack =
          '${t.title} ${t.description} ${t.category} ${t.priority}'.toLowerCase();
      return haystack.contains(q);
    }).toList();

    final priorityRank = {'High': 0, 'Medium': 1, 'Low': 2};
    switch (sortBy.value) {
      case 'Priority':
        list.sort((a, b) {
          final pa = priorityRank[a.priority] ?? 9;
          final pb = priorityRank[b.priority] ?? 9;
          if (pa != pb) return pa.compareTo(pb);
          return a.dueDate.compareTo(b.dueDate);
        });
        break;
      case 'Title':
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case 'Created':
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Due date':
      default:
        list.sort((a, b) {
          final d = a.dueDate.compareTo(b.dueDate);
          if (d != 0) return d;
          return a.dueTime.compareTo(b.dueTime);
        });
    }
    return list;
  }

  List<TaskModel> tasksForDate(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return tasks.where((t) => t.dueDate == key).toList();
  }

  bool hasTasksOn(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    return tasks.any((t) => t.dueDate == key);
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final user = await _auth.restore();
      if (user == null) {
        userId = '';
        displayName.value = '';
        tasks.clear();
        return;
      }
      userId = user.id;
      displayName.value = user.fullName.split(' ').first;
      final list = await _svc.getByUser(userId);
      tasks.assignAll(list);
    } catch (e) {
      Get.snackbar(
        'Could not load tasks',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<bool> put({
    TaskModel? old,
    required String title,
    required String desc,
    required DateTime date,
    required String time,
    required String priority,
    required String category,
    bool reminder = false,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      Get.snackbar(
        'Title required',
        'Enter a task title.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    if (userId.isEmpty) {
      await load();
      if (userId.isEmpty) {
        Get.snackbar(
          'Not signed in',
          'Please log in again to save tasks.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    }

    isSaving.value = true;
    try {
      final task = TaskModel(
        id: old?.id ?? const Uuid().v4(),
        userId: userId,
        title: trimmed,
        description: desc,
        dueDate: _formatDate(date),
        dueTime: time,
        priority: priority,
        category: category,
        isCompleted: old?.isCompleted ?? false,
        reminder: reminder,
        createdAt: old?.createdAt ?? DateTime.now().toIso8601String(),
      );

      await _svc.save(task);

      final index = tasks.indexWhere((e) => e.id == task.id);
      if (index < 0) {
        tasks.add(task);
      } else {
        tasks[index] = task;
      }
      tasks.refresh();

      Get.snackbar(
        old == null ? 'Task saved' : 'Task updated',
        old == null
            ? '“${task.title}” was added successfully.'
            : '“${task.title}” was updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Save failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggle(TaskModel task) async {
    if (task.userId != userId) return;
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    try {
      await _svc.save(updated);
      final i = tasks.indexWhere((e) => e.id == task.id);
      if (i >= 0) {
        tasks[i] = updated;
        tasks.refresh();
      }
      Get.snackbar(
        updated.isCompleted ? 'Completed' : 'Marked pending',
        '“${updated.title}” updated.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Update failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> remove(TaskModel task) async {
    if (task.userId != userId) return;
    try {
      final deleted = await _svc.delete(task.id, userId);
      if (deleted > 0) {
        tasks.removeWhere((e) => e.id == task.id);
        tasks.refresh();
        Get.snackbar(
          'Task deleted',
          '“${task.title}” was removed.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Delete failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void clearSessionData() {
    userId = '';
    displayName.value = '';
    tasks.clear();
    searchQuery.value = '';
    filter.value = 'All';
    sortBy.value = 'Due date';
  }
}
