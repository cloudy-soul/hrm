import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/utils/csv_export_helper.dart';

class ProjectDetailPage extends StatefulWidget {
  final Map<String, dynamic> project;
  final String userRole;
  final int? userId;

  const ProjectDetailPage({super.key, required this.project, required this.userRole, this.userId});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  late Future<List<dynamic>> _tasksFuture;
  late Future<List<dynamic>> _employeesFuture;

  @override
  void initState() {
    super.initState();
    _refreshTasks();
    _employeesFuture = ApiService.getEmployees();
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = ApiService.getTasksForProject(widget.project['id']);
    });
  }

  void _addTask(String title, int employeeId) async {
    try {
      await ApiService.createTask({
        'title': title,
        'description': 'Added from project details',
        'projectId': widget.project['id'],
        'status': 'TODO',
        'assignedToId': employeeId,
      });
      _refreshTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Task added successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to add task: $e")),
        );
      }
    }
  }

  void _showAddTaskDialog() {
    final taskTitleController = TextEditingController();
    int? selectedEmployeeId;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add and Assign Task"),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              // Wrap the Column in a SingleChildScrollView to prevent overflow
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: taskTitleController,
                      decoration: const InputDecoration(labelText: "Task Title"),
                      autofocus: true,
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder<List<dynamic>>(
                      future: _employeesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text("No employees available to assign.");
                        }
                        final employees = snapshot.data!;
                        return DropdownButtonFormField<int>(
                          isExpanded: true,
                          hint: const Text("Assign to an employee"),
                          value: selectedEmployeeId,
                          onChanged: (value) {
                            setState(() {
                              selectedEmployeeId = value;
                            });
                          },
                          items: employees.map<DropdownMenuItem<int>>((employee) {
                            return DropdownMenuItem<int>(
                              value: employee['id'],
                              child: Text(
                                  "${employee['firstName']} ${employee['lastName']}"),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (taskTitleController.text.isNotEmpty && selectedEmployeeId != null) {
                  _addTask(taskTitleController.text, selectedEmployeeId!);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter a title and assign an employee."),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              },
              child: const Text("Add Task"),
            ),
          ],
        );
      },
    );
  }

  void _exportTasksToCSV(List<dynamic> tasks) async {
    try {
      await CsvExportHelper.exportToCSV(
        data: tasks.map((t) => Map<String, dynamic>.from(t)).toList(),
        filename: '${widget.project['name']}_tasks_export',
        headers: ['ID', 'Title', 'Description', 'Status', 'Assignee', 'Due Date'],
        keys: ['id', 'title', 'description', 'status', 'assignedToName', 'dueDate'],
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tasks exported successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  void _showManageAccessDialog(int currentUserId) async {
    try {
      final employees = await _employeesFuture;
      final accessList = await ApiService.getProjectAccessList(widget.project['id']);

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text("Manage Project Access"),
                content: SizedBox(
                  width: double.maxFinite,
                  height: 400,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final employee = employees[index];
                      final employeeId = employee['id'];

                      // Find access record for this employee
                      final accessRecord = accessList.firstWhere(
                        (a) => a['employeeId'] == employeeId,
                        orElse: () => null,
                      );

                      String currentAccess = accessRecord?['accessLevel'] ?? 'NO_ACCESS';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Text("${employee['firstName']} ${employee['lastName']}"),
                          subtitle: Text("Current: $currentAccess"),
                          trailing: DropdownButton<String>(
                            value: currentAccess,
                            items: const [
                              DropdownMenuItem(value: 'NO_ACCESS', child: Text('No Access')),
                              DropdownMenuItem(value: 'READ', child: Text('Read')),
                              DropdownMenuItem(value: 'WRITE', child: Text('Write')),
                            ],
                            onChanged: (newAccess) async {
                              try {
                                if (newAccess == 'NO_ACCESS' && accessRecord != null) {
                                  await ApiService.revokeProjectAccess(employeeId, widget.project['id']);
                                } else if (newAccess != 'NO_ACCESS') {
                                  await ApiService.grantProjectAccess(
                                    employeeId: employeeId,
                                    projectId: widget.project['id'],
                                    accessLevel: newAccess!,
                                    adminId: currentUserId,
                                  );
                                }

                                // Refresh the dialog
                                final updatedAccessList = await ApiService.getProjectAccessList(widget.project['id']);
                                setDialogState(() {
                                  accessList.clear();
                                  accessList.addAll(updatedAccessList);
                                });

                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Access updated for ${employee['firstName']}')),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to update access: $e')),
                                  );
                                }
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ],
              );
            },
          );
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load access data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = widget.userRole == 'ADMIN';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project['name'] ?? 'Project Details'),
        actions: isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.security),
                  onPressed: () {
                    if (widget.userId != null) {
                      _showManageAccessDialog(widget.userId!);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('User ID not available')),
                      );
                    }
                  },
                  tooltip: 'Manage Access',
                ),
              ]
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(widget.project['description'] ?? 'No description provided.'),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Project Tasks", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.teal, size: 24),
                      onPressed: () async {
                        final tasks = await _tasksFuture;
                        _exportTasksToCSV(tasks);
                      },
                      tooltip: 'Export tasks to CSV',
                    ),
                    if (isAdmin)
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.blue, size: 30),
                        onPressed: _showAddTaskDialog,
                        tooltip: 'Add a new task',
                      ),
                  ],
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: _tasksFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No tasks have been assigned to this project yet."));
                  }
                  final tasks = snapshot.data!;
                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return ListTile(
                        leading: Icon(
                          task['status'] == 'COMPLETED' ? Icons.check_circle : Icons.watch_later_outlined,
                          color: task['status'] == 'COMPLETED' ? Colors.green : Colors.orange,
                        ),
                        title: Text(task['title'] ?? 'No Title'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Status: ${task['status']}"),
                            Text("Assignee: ${task['assignedToName'] ?? 'Unassigned'}"),
                          ],
                        ),
                        trailing: isAdmin
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () async {
                                  await ApiService.deleteTask(task['id']);
                                  _refreshTasks();
                                },
                                tooltip: 'Delete task',
                              )
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
