import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:alaafirebase2/models/tasks.dart';
import 'package:flutter/foundation.dart';

class TaskVM {
  FirebaseFirestore _db = FirebaseFirestore.instance;
  List<AppTask> tasks = [];

  Future<void> addNewTask({
    required String title,
    required String description,
    required String projectId,
    List<String>? users,
    DateTime? startAt,
    DateTime? endAt,
    String? status,
    double? progress,
  }) async {
    AppTask task = AppTask(
      title: title,
      description: description,
      users: users,
      startAt: startAt,
      endAt: endAt,
      status: status ?? 'Todo',
      progress: progress ?? 0.0,
    );

    Map<String, dynamic> data = task.toJson();

    await _db.collection("projects").doc(projectId).collection("tasks").add(data);
  }

  Future<void> editTask({
    required String taskId,
    required String projectId,
    String? title,
    String? description,
    List<String>? users,
    DateTime? startAt,
    DateTime? endAt,
    String? status,
    double? progress,
  }) async {
    DocumentReference taskRef = _db
        .collection("projects")
        .doc(projectId)
        .collection("tasks")
        .doc(taskId);

    Map<String, dynamic> updateData = {};

    if (title != null) updateData['title'] = title;
    if (description != null) updateData['description'] = description;
    if (users != null) updateData['users'] = users;
    if (startAt != null) updateData['startAt'] = startAt.toIso8601String();
    if (endAt != null) updateData['endAt'] = endAt.toIso8601String();
    if (status != null) updateData['status'] = status;
    if (progress != null) updateData['progress'] = progress;

    await taskRef.update(updateData);
  }

  Future<void> deleteTask({
    required String taskId,
    required String projectId,
  }) async {
    await _db
        .collection("projects")
        .doc(projectId)
        .collection("tasks")
        .doc(taskId)
        .delete();
  }

  Future<List<AppTask>> loadTasksByProject(String projectId) async {
    try {
      QuerySnapshot<Map<String, dynamic>> firebaseTasks = await _db
          .collection("projects")
          .doc(projectId)
          .collection("tasks")
          .get();
      List<QueryDocumentSnapshot<
          Map<String, dynamic>>> tasksDocuments = firebaseTasks.docs;

      tasks = tasksDocuments.map((item) {
        AppTask task = AppTask.fromJson(item.data());
        // Set the document ID as the taskId since Firestore document ID is used for edit/delete operations
        task.taskId = item.id;
        return task;
      }).toList();
      return tasks;
    }
    catch (e) {
      // Handle error
      print("Error loading tasks: $e");
      return [];
    }
  }
}