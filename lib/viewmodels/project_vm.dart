import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:alaafirebase2/models/projects.dart';

class ProjectVM {
  FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Project> projects = [];

  Future<void> addNewProject({
    required String title,
    required String description,
    List<String>? users,
    DateTime? startAt,
    DateTime? endAt,
    String? status,
    double? progress,
  }) async {
    DocumentReference<Map<String, dynamic>> docRef =
    _db.collection("projects").doc();
    Project project = Project(
      projectId: docRef.id,
      title: title,
      description: description,
      users: users,
      startAt: startAt,
      endAt: endAt,
      status: status,
      progress: progress,
    );

    Map<String, dynamic> data = project.toJson();
    await docRef.set(data);
  }


  Future<List<Project>> loadAllProjects() async {
    QuerySnapshot<Map<String, dynamic>> firebaseProjects = await _db.collection("projects").get();
    List<QueryDocumentSnapshot<Map<String, dynamic>>> projectsDocuments = firebaseProjects.docs;

    projects = projectsDocuments.map((item) => Project.fromJson(item.data())).toList();
    return projects;
  }
}