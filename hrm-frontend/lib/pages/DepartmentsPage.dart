import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';

class DepartmentsPage extends StatefulWidget {
  final bool isAdmin;

  const DepartmentsPage({super.key, this.isAdmin = false});

  @override
  State<DepartmentsPage> createState() => _DepartmentsPageState();
}

class _DepartmentsPageState extends State<DepartmentsPage> {
  late Future<List<dynamic>> _departmentsFuture;
  late Future<List<dynamic>> _employeesFuture;
  final ScrollController _scrollController = ScrollController(); // Added scroll controller

  @override
  void initState() {
    super.initState();
    _loadDepartments();
    _employeesFuture = ApiService.getEmployees();
  }

  void _loadDepartments() {
    setState(() {
      _departmentsFuture = ApiService.getDepartments();
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _showAddDepartmentDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    int? selectedManagerId;
    List<int> selectedEmployeeIds = [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Department'),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Department Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<dynamic>>(
                    future: _employeesFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      final employees = snapshot.data!;
                      return DropdownButtonFormField<int>(
                        hint: const Text("Select Manager (Optional)"),
                        value: selectedManagerId,
                        onChanged: (value) {
                          setState(() {
                            selectedManagerId = value;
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
                  ),
                  const SizedBox(height: 16),
                  const Text("Add Employees"),
                  const SizedBox(height: 8),
                  FutureBuilder<List<dynamic>>(
                    future: _employeesFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox.shrink();
                      final employees = snapshot.data!;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: employees.map((employee) {
                          final bool isSelected = selectedEmployeeIds.contains(employee['id']);
                          return CheckboxListTile(
                            title: Text("${employee['firstName']} ${employee['lastName']}"),
                            value: isSelected,
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  selectedEmployeeIds.add(employee['id']);
                                } else {
                                  selectedEmployeeIds.remove(employee['id']);
                                }
                              });
                            },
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
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a department name')),
                );
                return;
              }

              final Map<String, dynamic> departmentData = {
                'name': nameController.text,
                'description': descriptionController.text,
                'employeeIds': selectedEmployeeIds,
              };

              if (selectedManagerId != null) {
                departmentData['managerId'] = selectedManagerId;
              }

              try {
                await ApiService.createAdminDepartment(departmentData);
                if (mounted) {
                  Navigator.pop(context);
                  _loadDepartments();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Department created successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to create department: $e')),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Departments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDepartments,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _departmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadDepartments,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.business, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 24),
                  Text(
                    'No Departments Found',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Departments will appear here once created',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          final departments = snapshot.data!;

          return ListView.builder(
            controller: _scrollController, // Attach the scroll controller
            padding: const EdgeInsets.all(16),
            itemCount: departments.length,
            itemBuilder: (context, index) {
              final dept = departments[index];
              return _buildDepartmentCard(dept);
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (widget.isAdmin)
            FloatingActionButton.extended(
              onPressed: _showAddDepartmentDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Department'),
            ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _scrollToTop,
            heroTag: 'scrollTop',
            child: const Icon(Icons.arrow_upward),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: _scrollToBottom,
            heroTag: 'scrollBottom',
            child: const Icon(Icons.arrow_downward),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentCard(Map<String, dynamic> dept) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showDepartmentDetails(dept);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.business,
                  color: Colors.indigo,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dept['name'] ?? 'Unnamed Department',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (dept['description'] != null && dept['description'].toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          dept['description'],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (dept['managerName'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Icon(Icons.person, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              'Manager: ${dept['managerName']}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showDepartmentDetails(Map<String, dynamic> dept) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.business, color: Colors.indigo, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    dept['name'] ?? 'Department',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (dept['description'] != null && dept['description'].toString().isNotEmpty)
              _buildDetailRow('Description', dept['description']),
            if (dept['managerName'] != null)
              _buildDetailRow('Manager', dept['managerName']),
            _buildDetailRow('Department ID', dept['id']?.toString() ?? 'N/A'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate to employees filtered by this department
                  // This would require passing department ID to EmployeeListPage
                },
                icon: const Icon(Icons.people),
                label: const Text('View Employees'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}