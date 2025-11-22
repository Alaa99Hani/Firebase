class AppTask {
  String? taskId;
  String? title;
  String? description;
  List<String>? users;
  DateTime? startAt;
  DateTime? endAt;
  String? imagePath;
  String? status;  // Add status for task management
  double? progress; // Add progress tracking


  AppTask({
    this.taskId,
    this.title,
    this.description,
    this.users,
    this.startAt,
    this.endAt,
    this.imagePath,
    this.status,
    this.progress,
  });

  factory AppTask.fromJson(Map<String, dynamic> json) {
    return AppTask(
      taskId: json['task_id'] as String?,
      title: json['title'] as String?,
      imagePath: json['image'] as String?,
      description: json['description'] as String?,
      users: (json['users'] as List<dynamic>?)?.map((e) => e as String).toList(),
      startAt: json['startAt'] != null ? DateTime.tryParse(json['startAt']) : null,
      endAt: json['endAt'] != null ? DateTime.tryParse(json['endAt']) : null,
      status: json['status'] as String?,  // Added status field
      progress: (json['progress'] != null)
          ? (json['progress'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'task_id': taskId,
      'title': title,
      'description': description,
      'image': imagePath,
      'users': users,
      'startAt': startAt?.toIso8601String(),
      'endAt': endAt?.toIso8601String(),
      'status': status,
      'progress': progress,
    };
  }
}