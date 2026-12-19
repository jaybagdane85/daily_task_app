class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String dueDate;
  final String dueTime;
  final String priority;
  final String category;
  final bool isCompleted;
  final bool reminder;
  final String createdAt;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.dueTime = '',
    this.priority = 'Medium',
    this.category = 'Personal',
    this.isCompleted = false,
    this.reminder = false,
    required this.createdAt,
  });

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final v = value.toLowerCase().trim();
      return v == 'true' || v == '1' || v == 'yes';
    }
    return false;
  }

  static String _asString(dynamic value, [String fallback = '']) {
    if (value == null) return fallback;
    return value.toString();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
    'dueDate': dueDate,
    'dueTime': dueTime,
    'priority': priority,
    'category': category,
    'isCompleted': isCompleted,
    'reminder': reminder,
    'createdAt': createdAt,
  };

  factory TaskModel.fromJson(Map<String, dynamic> j) => TaskModel(
    id: _asString(j['id']),
    userId: _asString(j['userId'] ?? j['user_id']),
    title: _asString(j['title']),
    description: _asString(j['description']),
    dueDate: _asString(j['dueDate'] ?? j['due_date']),
    dueTime: _asString(j['dueTime'] ?? j['due_time']),
    priority: _asString(j['priority'], 'Medium'),
    category: _asString(j['category'], 'Personal'),
    isCompleted: _asBool(j['isCompleted'] ?? j['is_completed']),
    reminder: _asBool(j['reminder']),
    createdAt: _asString(j['createdAt'] ?? j['created_at']),
  );

  /// SQLite row mapping — stores booleans as INTEGER and full TEXT fields.
  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'description': description,
    'due_date': dueDate,
    'due_time': dueTime,
    'priority': priority,
    'category': category,
    'is_completed': isCompleted ? 1 : 0,
    'reminder': reminder ? 1 : 0,
    'created_at': createdAt,
  };

  factory TaskModel.fromMap(Map<String, dynamic> m) => TaskModel(
    id: _asString(m['id']),
    userId: _asString(m['user_id']),
    title: _asString(m['title']),
    description: _asString(m['description']),
    dueDate: _asString(m['due_date']),
    dueTime: _asString(m['due_time']),
    priority: _asString(m['priority'], 'Medium'),
    category: _asString(m['category'], 'Personal'),
    isCompleted: _asBool(m['is_completed']),
    reminder: _asBool(m['reminder']),
    createdAt: _asString(m['created_at']),
  );

  TaskModel copyWith({
    String? title,
    String? description,
    String? dueDate,
    String? dueTime,
    String? priority,
    String? category,
    bool? isCompleted,
    bool? reminder,
  }) => TaskModel(
    id: id,
    userId: userId,
    title: title ?? this.title,
    description: description ?? this.description,
    dueDate: dueDate ?? this.dueDate,
    dueTime: dueTime ?? this.dueTime,
    priority: priority ?? this.priority,
    category: category ?? this.category,
    isCompleted: isCompleted ?? this.isCompleted,
    reminder: reminder ?? this.reminder,
    createdAt: createdAt,
  );
}
