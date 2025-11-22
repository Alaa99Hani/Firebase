import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:alaafirebase2/models/app_user.dart';
import 'package:alaafirebase2/models/projects.dart';
import 'package:alaafirebase2/viewmodels/UserState.dart';
import 'package:alaafirebase2/viewmodels/user_vm.dart';

class MultiSelectionForUser extends StatefulWidget {
  final List<AppUser> selectedUsers;
  final ValueChanged<List<AppUser>> onChanged;
  final String? projectId;  // Optional project ID to filter users
  final List<String>? initialUserIds;  // User IDs to pre-select (useful for edit mode)

  const MultiSelectionForUser({
    Key? key,
    required this.selectedUsers,
    required this.onChanged,
    this.projectId,
    this.initialUserIds,
  }) : super(key: key);

  @override
  State<MultiSelectionForUser> createState() => _MultiSelectionForUserState();
}

class _MultiSelectionForUserState extends State<MultiSelectionForUser> {
  Project? _project;

  @override
  void initState() {
    super.initState();
    if (widget.projectId != null) {
      _loadProjectDetails();
    }
  }

  Future<void> _loadProjectDetails() async {
    if (widget.projectId != null) {
      try {
        DocumentSnapshot<Map<String, dynamic>> projectDoc =
            await FirebaseFirestore.instance.collection("projects").doc(widget.projectId).get();

        if (projectDoc.exists) {
          setState(() {
            _project = Project.fromJson(projectDoc.data()!);
          });
        }
      } catch (e) {
        debugPrint("Error loading project details: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserVM, UserState>(
      builder: (ctx, state) {
        if (state is LoadingUser) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is LoadedUser) {
          // Filter users based on project assignment if projectId is provided
          List<AppUser> filteredUsers = state.users;
          if (widget.projectId != null && _project != null) {
            // Only include users that are assigned to this project
            filteredUsers = state.users
                .where((user) => user.id != null &&
                          (_project?.users?.contains(user.id) ?? false))
                .toList();
          }

          // If initialUserIds are provided and no users are selected yet, pre-select them
          List<AppUser> currentSelectedUsers = widget.selectedUsers;
          if (widget.initialUserIds != null && widget.selectedUsers.isEmpty) {
            currentSelectedUsers = filteredUsers
                .where((user) => user.id != null && widget.initialUserIds!.contains(user.id))
                .toList();
          }

          return MultiSelectDialogField<AppUser>(
            items: filteredUsers
                .map((user) => MultiSelectItem(user, user.name ?? "Unnamed User"))
                .toList(),
            title: const Text("Assign to"),
            selectedColor: Theme.of(context).primaryColor,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            ),
            buttonIcon: Icon(
              Icons.group_add_outlined,
              color: Colors.grey.shade700,
            ),
            buttonText: Text(
              "Select Users",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
              ),
            ),
            searchable: true,
            initialValue: currentSelectedUsers,
            listType: MultiSelectListType.CHIP,
            onConfirm: (values) {
              widget.onChanged(values);
            },
            chipDisplay: MultiSelectChipDisplay(
              chipColor: Theme.of(context).primaryColor,
              textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
              onTap: (value) {
                List<AppUser> newValues = List.from(currentSelectedUsers);
                newValues.remove(value);
                widget.onChanged(newValues);
              },
            ),
          );
        } else if (state is ErrorUser) {
          return Center(child: Text(state.message));
        } else {
          return const Center(child: Text('Unexpected error loading users'));
        }
      },
    );
  }
}
