import 'package:alaafirebase2/models/app_user.dart';
import 'package:alaafirebase2/models/tasks.dart';
import 'package:alaafirebase2/views/components/MultiSelectionForUser.dart';
import 'package:flutter/material.dart';
import 'package:alaafirebase2/viewmodels/task_vm.dart';
import 'package:alaafirebase2/viewmodels/UserState.dart';
import 'package:alaafirebase2/viewmodels/user_vm.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../components/custom_button.dart';
import '../components/custom_textfield.dart';

class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  String? projectId;
  String? taskId; // For edit mode
  AppTask? _taskToEdit; // Store the task being edited
  bool _isEditing = false; // Flag to indicate if we're in edit mode
  final _taskVM = TaskVM();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  DateTime? startDate;
  DateTime? deadline;
  List<AppUser> _selectedUsers = [];
  String? selectedStatus = "Todo";
  bool _isProjectIdLoaded = false;
  bool _hasInitializedUsers = false; // Flag to track if we've initialized users for editing

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();


    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is List && args.length == 2) {

      projectId = args[0];
      _taskToEdit = args[1] as AppTask;
      taskId = _taskToEdit?.taskId;
      _isEditing = true;


      if (_taskToEdit != null) {
        titleController.text = _taskToEdit!.title ?? "";
        descriptionController.text = _taskToEdit!.description ?? "";
        startDate = _taskToEdit?.startAt;
        deadline = _taskToEdit?.endAt;
        selectedStatus = _taskToEdit?.status ?? "Todo";

      }
    } else if (args is String) {

      projectId = args;
      _isEditing = false;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _initializeSelectedUsers(List<AppUser> allUsers) async {
    if (_isEditing && !_hasInitializedUsers && _taskToEdit?.users != null) {

      List<AppUser> initiallyAssignedUsers = allUsers
          .where((user) => user.id != null && _taskToEdit!.users!.contains(user.id))
          .toList();

      if (mounted) {
        setState(() {
          _selectedUsers = initiallyAssignedUsers;
          _hasInitializedUsers = true;
        });
      }
    }
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          deadline = picked;
        }
      });
    }
  }

  Future<void> _saveTask() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a task title")),
      );
      return;
    }

    if (projectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Project ID is required. Please go back and try again.")),
      );
      return;
    }

    try {
      if (_isEditing && taskId != null) {
        // Editing existing task
        List<String> updatedUsers = _selectedUsers.map((user) => user.id!).toList();

        await _taskVM.editTask(
          taskId: taskId!,
          projectId: projectId!,
          title: titleController.text,
          description: descriptionController.text,
          startAt: startDate,
          endAt: deadline,
          status: selectedStatus,
          users: updatedUsers,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Task updated successfully")),
        );
      } else {
        // Adding new task
        await _taskVM.addNewTask(
          title: titleController.text,
          description: descriptionController.text,
          projectId: projectId!,
          startAt: startDate,
          endAt: deadline,
          status: selectedStatus,
          users: _selectedUsers.map((user) => user.id!).toList(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Task saved successfully")),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving task: $e")),
      );
    }
  }

  Future<void> _deleteTask() async {
    if (taskId != null && projectId != null) {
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

        if (taskId != null && taskId!.isNotEmpty) {
          try {
            await _taskVM.deleteTask(taskId: taskId!, projectId: projectId!);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Task deleted successfully")),
            );
            Navigator.pop(context);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error deleting task: $e")),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Error: Cannot delete task with missing ID")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return BlocBuilder<UserVM, UserState>(
      builder: (context, userState) {
        if (userState is LoadedUser && !_hasInitializedUsers && _isEditing) {
          _initializeSelectedUsers(userState.users);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? "Edit Task" : "Add Task"),
            actions: _isEditing
                ? [
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: _deleteTask,
                    ),
                  ]
                : [],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(label: "Task Title", controller: titleController),
                  CustomTextField(
                      label: "Description", controller: descriptionController),
                  const SizedBox(height: 12),

                  // Date pickers
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(context, true),
                          icon: const Icon(Icons.calendar_today_outlined, size: 18),
                          label: Text(startDate == null
                              ? "Start Date"
                              : dateFormat.format(startDate!)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(context, false),
                          icon: const Icon(Icons.flag_outlined, size: 18),
                          label: Text(deadline == null
                              ? "Deadline"
                              : dateFormat.format(deadline!)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Upgraded user assignment
                  const Text(
                    'Assign Users',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  MultiSelectionForUser(
                    selectedUsers: _selectedUsers,
                    onChanged: (values) {
                      setState(() {
                        _selectedUsers = values;
                      });
                    },
                    projectId: projectId,
                    initialUserIds: _isEditing ? _taskToEdit?.users : null,
                  ),
                  const SizedBox(height: 16),

                  // Status dropdown
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    items: ["Todo", "In Progress", "Done"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedStatus = val;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Status",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  CustomButton(text: _isEditing ? "Update Task" : "Save Task", onPressed: _saveTask),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
