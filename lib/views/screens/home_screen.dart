import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:alaafirebase2/models/projects.dart';
import 'package:alaafirebase2/viewmodels/project_vm.dart';
import '../components/project_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProjectVM projectVM = ProjectVM();
  List<Project> projects = []; // to store fetched projects

  @override
  void initState() {
    super.initState();
    _loadProjects(); // Load projects when the screen is initialized
  }

  Future<void> _loadProjects() async {
    List<Project> loadedProjects = await projectVM.loadAllProjects();
    setState(() {
      projects = loadedProjects; // Update the projects state
    });
  }

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Projects"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.grey[200],
              child: const Icon(Icons.person, color: Colors.black87),
            ),
          ),
        ],
      ),
      body: projects.isEmpty
          ? const Center(child: CircularProgressIndicator()) // Loading indicator while fetching data
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: projects.length,
        itemBuilder: (context, index) => ProjectCard(
          title: projects[index].title ?? "No Title",
          description: projects[index].description ?? "No Description",
          teamCount: projects[index].users?.length ?? 0,
          startDate: projects[index].startAt ?? DateTime.now(),
          deadline: projects[index].endAt ?? DateTime.now(),
          onTap: () => Navigator.pushNamed(context, '/project_details',arguments: projects[index] ), // Pass project id for details if needed
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add_project'),
        label: const Text("Add Project"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
