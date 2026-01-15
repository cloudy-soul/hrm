import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';

class CreateTeamPage extends StatefulWidget {
  const CreateTeamPage({super.key});

  @override
  State<CreateTeamPage> createState() => _CreateTeamPageState();
}

class _CreateTeamPageState extends State<CreateTeamPage> {
  final _formKey = GlobalKey<FormState>();
  final _teamNameController = TextEditingController();
  late Future<List<dynamic>> _employeesFuture;
  final List<int> _selectedEmployeeIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Use the admin endpoint to get all employees for selection
    _employeesFuture = ApiService.getEmployees();
  }

  void _handleCreateTeam() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedEmployeeIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select at least one employee.")),
        );
        return;
      }
      setState(() => _isLoading = true);
      try {
        // Use the admin-specific endpoint for creating a team
        await ApiService.createAdminTeam({
          'name': _teamNameController.text,
          'employeeIds': _selectedEmployeeIds,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Team created successfully!")),
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to create team: $e")),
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
        title: const Text("Create New Team"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _teamNameController,
                decoration: const InputDecoration(labelText: "Team Name"),
                validator: (v) => v!.isEmpty ? "Team name is required" : null,
              ),
              const SizedBox(height: 24),
              const Text("Select Team Members", style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: _employeesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Center(child: Text("Could not load employees."));
                    }
                    final employees = snapshot.data!;
                    return ListView.builder(
                      itemCount: employees.length,
                      itemBuilder: (context, index) {
                        final employee = employees[index];
                        final bool isSelected = _selectedEmployeeIds.contains(employee['id']);
                        return CheckboxListTile(
                          title: Text("${employee['firstName'] ?? ''} ${employee['lastName'] ?? ''}"),
                          subtitle: Text(employee['position'] ?? 'N/A'),
                          value: isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedEmployeeIds.add(employee['id'] as int);
                              } else {
                                _selectedEmployeeIds.remove(employee['id'] as int);
                              }
                            });
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleCreateTeam,
                  child: _isLoading ? const CircularProgressIndicator() : const Text("Create Team"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
