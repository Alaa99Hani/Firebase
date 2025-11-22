import 'package:alaafirebase2/models/app_user.dart';
import 'package:alaafirebase2/models/Projects.dart';
import 'package:alaafirebase2/viewmodels/project_vm.dart';
import 'package:alaafirebase2/viewmodels/UserState.dart';
import 'package:alaafirebase2/viewmodels/user_vm.dart';
import 'package:alaafirebase2/views/components/MultiSelectionForUser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import '../components/custom_button.dart';
import '../components/custom_textfield.dart';

class AddNewProjectScreen extends StatefulWidget {
  const AddNewProjectScreen({super.key});

  @override
  State<AddNewProjectScreen> createState() => _AddNewProjectScreenState();
}

class _AddNewProjectScreenState extends State<AddNewProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _startAtController = TextEditingController();
  final TextEditingController _endAtController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _progressController = TextEditingController();

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  List<AppUser> _selectedUsers = [];
  ProjectVM projectVM = ProjectVM();


  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = _dateFormat.format(picked);
    }
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      projectVM.addNewProject(
        title: _titleController.text,
        description: _descriptionController.text,
        users: _selectedUsers.map((user) => user.id!).toList(),
        startAt: DateTime.tryParse(_startAtController.text),
        endAt: DateTime.tryParse(_endAtController.text),
        status: _statusController.text,
        progress: double.tryParse(_progressController.text),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Project created successfully!')),
      );

      debugPrint('Project created: ${_titleController.text}');
      _formKey.currentState?.reset();
      Navigator.pushNamed(context, "/home");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Project')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(label: 'Title', controller: _titleController),
              CustomTextField(label: 'Description', controller: _descriptionController),

              const SizedBox(height: 8),

              Text('Assign Users',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),

              const SizedBox(height: 6),

              MultiSelectionForUser(
                selectedUsers: _selectedUsers,
                onChanged: (values) {
                  setState(() => _selectedUsers = values);
                },
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: () => _selectDate(context, _startAtController),
                child: AbsorbPointer(
                  child: CustomTextField(label: 'Start Date', controller: _startAtController),
                ),
              ),
              GestureDetector(
                onTap: () => _selectDate(context, _endAtController),
                child: AbsorbPointer(
                  child: CustomTextField(label: 'End Date', controller: _endAtController),
                ),
              ),

              CustomTextField(label: 'Status', controller: _statusController),
              CustomTextField(label: 'Progress (%)', controller: _progressController),

              const SizedBox(height: 24),

              CustomButton(
                text: 'Save Project',
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}