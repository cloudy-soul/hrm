import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/app_theme.dart'; // Import the new theme

class TeamManagementPage extends StatefulWidget {
  final int employeeId;
  final String userRole; // Added to check for admin privileges

  const TeamManagementPage({super.key, required this.employeeId, required this.userRole});

  @override
  State<TeamManagementPage> createState() => _TeamManagementPageState();
}

class _TeamManagementPageState extends State<TeamManagementPage> {
  late Future<List<dynamic>> _teamsFuture;
  late Future<List<dynamic>> _allEmployeesFuture;

  @override
  void initState() {
    super.initState();
    _loadTeams();
    // Fetch all employees for the add member dialog
    if (widget.userRole == 'ADMIN') {
      _allEmployeesFuture = ApiService.getEmployees();
    }
  }

  void _loadTeams() {
    setState(() {
      // Admins should see all teams, not just their own.
      if (widget.userRole == 'ADMIN') {
        _teamsFuture = ApiService.getAdminTeams();
      } else {
        _teamsFuture = ApiService.getTeamsForEmployee(widget.employeeId);
      }
    });
  }

  void _showAddEmployeeDialog(int teamId) {
    int? selectedEmployeeId;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Employee to Team'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return FutureBuilder<List<dynamic>>(
                future: _allEmployeesFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final employees = snapshot.data!;
                  return DropdownButtonFormField<int>(
                    hint: const Text("Select Employee"),
                    value: selectedEmployeeId,
                    onChanged: (value) {
                      setState(() {
                        selectedEmployeeId = value;
                      });
                    },
                    items: employees.map<DropdownMenuItem<int>>((employee) {
                      return DropdownMenuItem<int>(
                        value: employee['id'],
                        child: Text("${employee['firstName']} ${employee['lastName']}"),
                      );
                    }).toList(),
                  );
                },
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (selectedEmployeeId != null) {
                  try {
                    await ApiService.addTeamMember(teamId, selectedEmployeeId!);
                    if (mounted) {
                      Navigator.pop(context);
                      _loadTeams(); // Refresh the list
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Employee added successfully!")),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed to add employee: $e")),
                      );
                    }
                  }
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isAdmin = widget.userRole == 'ADMIN';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? "Manage Teams" : "My Teams"),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _teamsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.pastelPink));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_work, size: 80, color: AppTheme.cream.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text(
                    isAdmin ? "No teams found." : "You are not assigned to any team.",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.cream),
                  ),
                ],
              ),
            );
          }

          final teams = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: teams.length,
            itemBuilder: (context, index) {
              final team = teams[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.group, color: AppTheme.pastelPink, size: 40),
                  title: Text(
                    team['name'] ?? 'No Name',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.cream),
                  ),
                  subtitle: Text(
                    team['department']?['name'] ?? 'N/A',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.cream.withOpacity(0.8)),
                  ),
                  trailing: isAdmin ? IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: AppTheme.pastelPink),
                    tooltip: 'Add Employee',
                    onPressed: () => _showAddEmployeeDialog(team['id']),
                  ) : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
