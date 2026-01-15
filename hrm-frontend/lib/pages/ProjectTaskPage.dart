import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/utils/csv_export_helper.dart';
import 'add_project_page.dart';
import 'project_detail_page.dart';

class ProjectTaskPage extends StatefulWidget {
  final int userId;
  final String userRole; // Pass the user's role

  const ProjectTaskPage({super.key, required this.userId, required this.userRole});

  @override
  State<ProjectTaskPage> createState() => _ProjectTaskPageState();
}

class _ProjectTaskPageState extends State<ProjectTaskPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<dynamic>> _projectsFuture;
  late Future<List<dynamic>> _tasksFuture;
  late Future<Map<String, dynamic>> _calendarDataFuture; // Changed from List to Map
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    bool isAdmin = widget.userRole == 'ADMIN';

    if (isAdmin) {
      // Admin fetches all projects and tasks
      _projectsFuture = ApiService.getAdminProjects();
      _tasksFuture = ApiService.getAdminTasks();
    } else {
      // Employee fetches only their assigned projects and tasks
      _projectsFuture = ApiService.getProjectsForEmployee(widget.userId);
      _tasksFuture = ApiService.getTasksForEmployee(widget.userId);
    }
    // Calendar data is now Map<String, dynamic>
    _calendarDataFuture = ApiService.getCalendarData(widget.userId);

    // No need to call setState here because FutureBuilder will handle UI updates
    // when the futures complete.
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isAdmin = widget.userRole == 'ADMIN';

    return Scaffold(
      appBar: AppBar(
        // Updated title based on role
        title: Text(isAdmin ? "All Projects & Tasks" : "My Projects & Tasks"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Projects"),
            Tab(text: "Tasks"),
            Tab(text: "Calendar"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProjectsTab(),
          _buildTasksTab(),
          _buildCalendarTab(),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddProjectPage()),
          ).then((_) => _loadData()); // Refresh data on return
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Project"),
      )
          : null,
    );
  }

  Widget _buildProjectsTab() {
    return FutureBuilder<List<dynamic>>(
      future: _projectsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));
        if (!snapshot.hasData || snapshot.data!.isEmpty)
          return const Center(child: Text("No projects found."));

        final projects = snapshot.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _exportProjectsToCSV(projects),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return Card(
              child: ListTile(
                title: Text(project['name'] ?? 'Unnamed Project',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(project['description'] ?? 'No description'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectDetailPage(
                              project: project,
                              userRole: widget.userRole,
                              userId: widget.userId),
                    ),
                  ).then((_) => _loadData()); // Refresh on return
                },
              ),
            );
          },
        ),
            ),
          ],
        );
      },
    );
  }

  void _exportProjectsToCSV(List<dynamic> projects) async {
    try {
      await CsvExportHelper.exportToCSV(
        data: projects.map((p) => Map<String, dynamic>.from(p)).toList(),
        filename: 'projects_export',
        headers: ['ID', 'Name', 'Description', 'Status', 'Team', 'Start Date', 'End Date'],
        keys: ['id', 'name', 'description', 'status', 'teamName', 'startDate', 'endDate'],
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Projects exported successfully!')),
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

  Widget _buildTasksTab() {
    return FutureBuilder<List<dynamic>>(
      future: _tasksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));
        if (!snapshot.hasData || snapshot.data!.isEmpty)
          return const Center(child: Text("No tasks found."));

        final tasks = snapshot.data!;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _exportTasksToCSV(tasks),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Card(
              child: ListTile(
                leading: Icon(
                  task['status'] == 'COMPLETED' ? Icons.check_circle : Icons
                      .pending,
                  color: task['status'] == 'COMPLETED' ? Colors.green : Colors
                      .orange,
                ),
                title: Text(task['title'] ?? 'Unnamed Task'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Project: ${task['projectName'] ?? 'N/A'}"),
                    Text("Assignee: ${task['assignedToName'] ?? 'Unassigned'}"),
                  ],
                ),
              ),
            );
          },
        ),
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
        filename: 'tasks_export',
        headers: ['ID', 'Title', 'Description', 'Status', 'Project', 'Assignee', 'Due Date'],
        keys: ['id', 'title', 'description', 'status', 'projectName', 'assignedToName', 'dueDate'],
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

  Widget _buildCalendarTab() {
    return FutureBuilder<Map<String, dynamic>>( // Change from List to Map
      future: _calendarDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text("Error loading calendar: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No upcoming events."));
        }

        // Extract tasks and leaves from the map
        final Map<String, dynamic> data = snapshot.data!;
        final List<dynamic> tasks = data['tasks'] as List? ?? [];
        final List<dynamic> leaves = data['leaves'] as List? ?? [];
        final List<dynamic> allEvents = [...tasks, ...leaves];

        if (allEvents.isEmpty) {
          return const Center(child: Text("No upcoming events."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: allEvents.length,
          itemBuilder: (context, index) {
            final event = allEvents[index];
            // Check if it's a task (has dueDate) or leave (has leaveType)
            bool isTask = event['dueDate'] != null;
            bool isLeave = event['leaveType'] != null;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  isTask ? Icons.assignment : Icons.time_to_leave,
                  color: isTask ? Colors.blue : Colors.green,
                ),
                title: Text(
                    event['title'] ?? event['leaveType'] ?? 'Unnamed Event'),
                subtitle: Text(
                  isTask
                      ? "Due: ${event['dueDate']?.toString().substring(0, 10) ??
                      'N/A'}"
                      : "From: ${event['startDate']?.toString().substring(
                      0, 10) ?? 'N/A'} To: ${event['endDate']
                      ?.toString()
                      .substring(0, 10) ?? 'N/A'}",
                ),
              ),
            );
          },
        );
      },
    );
  }
}