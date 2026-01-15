import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'create_team_page.dart';

class AddProjectPage extends StatefulWidget {
  const AddProjectPage({super.key});

  @override
  State<AddProjectPage> createState() => _AddProjectPageState();
}

class _AddProjectPageState extends State<AddProjectPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Task creation controllers
  final _taskTitleController = TextEditingController();
  int? _selectedAssigneeId;

  Future<List<dynamic>>? _teamsFuture;
  List<dynamic> _teamMembers = [];
  final List<Map<String, dynamic>> _tasksToCreate = [];
  int? _selectedTeamId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _refreshTeams();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _taskTitleController.dispose();
    super.dispose();
  }

  void _refreshTeams() {
    setState(() {
      _teamsFuture = ApiService.getTeams();
    });
  }

  void _navigateAndCreateTeam() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CreateTeamPage()),
    );
    if (result == true) {
      _refreshTeams();
    }
  }

  void _onTeamChanged(int? teamId) async {
    setState(() {
      _selectedTeamId = teamId;
      _teamMembers = [];
      _tasksToCreate.clear();
      _selectedAssigneeId = null;
    });

    if (teamId != null) {
      try {
        final members = await ApiService.getEmployeesByTeam(teamId);
        setState(() {
          _teamMembers = members;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load team members: $e")),
        );
      }
    }
  }

  void _addTaskToList() {
    if (_taskTitleController.text.isNotEmpty && _selectedAssigneeId != null) {
      final assignee = _teamMembers.firstWhere((m) => m['id'] == _selectedAssigneeId);
      setState(() {
        _tasksToCreate.add({
          'title': _taskTitleController.text,
          'assigneeId': _selectedAssigneeId,
          'assigneeName': "${assignee['firstName']} ${assignee['lastName']}",
          'status': 'TODO', // Corrected status from PENDING
        });
        _taskTitleController.clear();
        _selectedAssigneeId = null;
      });
    }
  }

  void _handleAddProject() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedTeamId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a team.")),
        );
        return;
      }
      setState(() => _isLoading = true);
      try {
        final newProject = await ApiService.createProject({
          'name': _nameController.text,
          'description': _descriptionController.text,
          'teamId': _selectedTeamId,
        });

        if (newProject['id'] != null && _tasksToCreate.isNotEmpty) {
          for (var task in _tasksToCreate) {
            await ApiService.createTask({
              'title': task['title'],
              'description': 'Assigned during project creation',
              'projectId': newProject['id'],
              'assignedToId': task['assigneeId'],
              'status': task['status'],
            });
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Project created successfully!")),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to create project: $e")),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Project"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Project Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<dynamic>>(
                future: _teamsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error loading teams: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No teams available. Create one first."));
                  }

                  final teams = snapshot.data!;
                  return DropdownButtonFormField<int>(
                    value: _selectedTeamId,
                    decoration: const InputDecoration(labelText: "Assign to Team"),
                    items: teams.map<DropdownMenuItem<int>>((team) {
                      return DropdownMenuItem<int>(
                        value: team['id'],
                        child: Text(team['name'] ?? 'Unnamed Team'),
                      );
                    }).toList(),
                    onChanged: _onTeamChanged,
                    validator: (id) => id == null ? "Please select a team" : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _navigateAndCreateTeam,
                child: const Text("or, Create a New Team"),
              ),

              if (_selectedTeamId != null) ...[
                const Divider(height: 32),
                const Text("Assign Tasks (Optional)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _taskTitleController,
                        decoration: const InputDecoration(labelText: "Task Title", isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        value: _selectedAssigneeId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Assign To", isDense: true),
                        items: _teamMembers.map<DropdownMenuItem<int>>((m) {
                          return DropdownMenuItem<int>(
                            value: m['id'],
                            child: Text("${m['firstName']} ${m['lastName']}", overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedAssigneeId = val),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.blue),
                      onPressed: _addTaskToList,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_tasksToCreate.isNotEmpty)
                  Container(
                    height: 150,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                    child: ListView.builder(
                      itemCount: _tasksToCreate.length,
                      itemBuilder: (context, index) {
                        final task = _tasksToCreate[index];
                        return ListTile(
                          dense: true,
                          title: Text(task['title']),
                          subtitle: Text("Assigned to: ${task['assigneeName']}"),
                          trailing: IconButton(icon: const Icon(Icons.delete, size: 20), onPressed: () => setState(() => _tasksToCreate.removeAt(index))),
                        );
                      },
                    ),
                  ),
              ],

              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleAddProject,
                  child: _isLoading ? const CircularProgressIndicator() : const Text("Add Project"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
