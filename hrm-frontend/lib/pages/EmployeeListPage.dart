import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/utils/csv_export_helper.dart';
import 'package:hrm/widgets/EmployeeCard.dart';
import 'EmployeeProfilePage.dart';

class EmployeeListPage extends StatefulWidget {
  final bool isAdmin;
  final int currentUserId; // ID of the logged-in user

  const EmployeeListPage({super.key, this.isAdmin = false, required this.currentUserId});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  late Future<List<dynamic>> _employeesFuture;
  final ScrollController _scrollController = ScrollController(); // Added scroll controller

  @override
  void initState() {
    super.initState();
    // Choose the correct API method based on the user's role
    if (widget.isAdmin) {
      _employeesFuture = ApiService.getEmployees();
    } else {
      _employeesFuture = ApiService.getEmployees();
    }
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

  void _exportEmployeesToCSV(List<dynamic> employees) async {
    try {
      // Flatten employee data for export
      List<Map<String, dynamic>> exportData = employees.map((emp) {
        return {
          'id': emp['id'],
          'firstName': emp['firstName'] ?? '',
          'lastName': emp['lastName'] ?? '',
          'username': emp['username'] ?? '',
          'email': emp['email'] ?? '',
          'position': emp['position'] ?? '',
          'department': emp['department']?['name'] ?? '',
          'hireDate': emp['hireDate'] ?? '',
          'salary': emp['salary'] ?? '',
          'isActive': emp['account']?['isActive'] ?? true,
        };
      }).toList();

      await CsvExportHelper.exportToCSV(
        data: exportData,
        filename: 'employees_export',
        headers: ['ID', 'First Name', 'Last Name', 'Username', 'Email', 'Position', 'Department', 'Hire Date', 'Salary', 'Active'],
        keys: ['id', 'firstName', 'lastName', 'username', 'email', 'position', 'department', 'hireDate', 'salary', 'isActive'],
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Employees exported successfully!')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? "Manage Employees" : "Company Directory"),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final employees = await _employeesFuture;
              _exportEmployeesToCSV(employees);
            },
            tooltip: 'Export CSV',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No employees found."));
          }

          final employees = snapshot.data!;
          final String userRole = widget.isAdmin ? 'ADMIN' : 'EMPLOYEE';

          return ListView.builder(
            controller: _scrollController, // Attach the scroll controller
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: employees.length,
            itemBuilder: (context, index) {
              final employee = employees[index];
              return EmployeeCard(
                name: "${employee['firstName'] ?? ''} ${employee['lastName'] ?? ''}",
                role: employee['position'] ?? 'N/A',
                department: employee['department']?['name'] ?? 'N/A', 
                isActive: employee['account']?['isActive'] ?? true,
                onViewProfile: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => EmployeeProfilePage(employeeId: employee['id'], currentUserId: widget.currentUserId, userRole: userRole)),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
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
}
