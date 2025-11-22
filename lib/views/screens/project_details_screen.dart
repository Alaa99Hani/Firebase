import 'package:alaafirebase2/models/app_user.dart';
import 'package:alaafirebase2/viewmodels/UserState.dart';
import 'package:alaafirebase2/viewmodels/user_vm.dart';
import 'package:alaafirebase2/views/components/task_card.dart'; // Corrected import
import 'package:flutter/material.dart';
import 'package:alaafirebase2/models/tasks.dart';
import 'package:alaafirebase2/models/projects.dart';
import 'package:alaafirebase2/viewmodels/task_vm.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ProjectDetailsScreen extends StatefulWidget {
  const ProjectDetailsScreen({super.key});

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  final TaskVM _taskVM = TaskVM();
  List<AppTask> _tasks = [];
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProjectTasks();
  }

  Future<void> _loadProjectTasks() async {
    final project = ModalRoute.of(context)?.settings.arguments as Project?;

    if (project != null && project.projectId != null) {
      await _taskVM.loadTasksByProject(project.projectId!);
      if (mounted) {
        setState(() {
          _tasks = _taskVM.tasks;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final project = ModalRoute.of(context)?.settings.arguments as Project?;
    final dateFormat = DateFormat('dd MMM yyyy');

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Error")),
        body: const Center(
            child: Text("Could not load project. Please go back and try again.")),
      );
    }

    final List<String> teamMemberIds = project.users ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title ?? "Project Details"),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/add_task',
            arguments: project.projectId,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("New Task"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.title ?? "No Title",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                project.description ?? "No Description",
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: Colors.indigo[400], size: 18),
                      const SizedBox(width: 6),
                      Text(project.startAt != null
                          ? "Start: ${dateFormat.format(project.startAt!)}"
                          : "Start: Not set"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.flag_outlined, color: Colors.red[400], size: 18),
                      const SizedBox(width: 6),
                      Text(project.endAt != null
                          ? "Due: ${dateFormat.format(project.endAt!)}"
                          : "Due: Not set"),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "Team Members",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              if (teamMemberIds.isEmpty)
                const Text("No team members assigned yet.")
              else
                SizedBox(
                  height: 40,
                  child: BlocBuilder<UserVM, UserState>(
                    builder: (context, userState) {
                      if (userState is LoadedUser) {
                        final List<AppUser> members = userState.users
                            .where((user) => teamMemberIds.contains(user.id))
                            .toList();

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: members.length,
                          itemBuilder: (context, index) {
                            final member = members[index];
                            final userInitial = member.name != null && member.name!.isNotEmpty
                                ? member.name![0].toUpperCase()
                                : 'U';
                            return Tooltip(
                              message: member.name ?? 'Unknown User',
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: Colors.grey.shade300,
                                    child: Text(
                                      userInitial,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  label: Text(member.name ?? 'Unknown User'),
                                  backgroundColor: Colors.indigo.withOpacity(0.1),
                                  labelStyle: TextStyle(
                                      color: Colors.indigo.shade900, fontWeight: FontWeight.w500),
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                              ),
                            );
                          },
                        );
                      }
                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                "Tasks",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _tasks.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("No tasks yet. Add your first task!"),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _tasks.length,
                          itemBuilder: (context, index) {
                            AppTask task = _tasks[index];
                            return TaskCard(
                              title: task.title ?? "Untitled Task",
                              description: task.description ?? "No description",
                              status: task.status ?? "Todo",
                              assignedUsers: task.users ?? [],
                              onEdit: () {
                                // Navigate to edit task screen
                                Navigator.pushNamed(
                                  context,
                                  '/add_task',
                                  arguments: [project.projectId, task],
                                );
                              },
                              onDelete: () async {
                                // Show confirmation dialog
                                bool confirm = await showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Delete Task"),
                                    content: const Text("Are you sure you want to delete this task? This action cannot be undone."),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  // Check if taskId is valid before attempting deletion
                                  if (task.taskId != null && task.taskId!.isNotEmpty) {
                                    try {
                                      await _taskVM.deleteTask(
                                        taskId: task.taskId!,
                                        projectId: project.projectId ?? "",
                                      );
                                      // Reload tasks after deletion
                                      await _loadProjectTasks();
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Task deleted successfully")),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text("Error deleting task: $e")),
                                        );
                                      }
                                    }
                                  } else {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Error: Cannot delete task with missing ID")),
                                      );
                                    }
                                  }
                                }
                              },
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }
}
