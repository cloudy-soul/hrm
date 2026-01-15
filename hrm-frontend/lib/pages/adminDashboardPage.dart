import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'EmployeeListPage.dart';
import 'leaveApprovalPage.dart';
import 'ProjectTaskPage.dart';
import 'SearchPage.dart';
import 'SettingsPage.dart';
import 'RegistrationApprovalPage.dart';
import 'DepartmentsPage.dart';
import 'AllTeamsPage.dart';
import 'loginPage.dart';

class AdminDashboardPage extends StatefulWidget {
  final Map<String, dynamic> user;
  const AdminDashboardPage({super.key, required this.user});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<Map<String, int>> _statsFuture;
  late Future<List<dynamic>> _latestLeaveRequestsFuture;
  late Future<List<dynamic>> _pendingUsersFuture;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  void _loadDashboardData() {
    setState(() {
      _statsFuture = _fetchStats();
      _latestLeaveRequestsFuture = ApiService.getPendingLeaveRequests();
      _pendingUsersFuture = ApiService.getPendingRegistrations();
    });
  }

  Future<Map<String, int>> _fetchStats() async {
    try {
      // Use Future.wait to fetch all stats in parallel
      final results = await Future.wait([
        ApiService.getEmployees(),
        ApiService.getAdminLeaveRequests(),
        ApiService.getAdminProjects(),
      ]);

      // Process the results
      final employees = results[0] as List;
      final leaveRequests = results[1] as List;
      final projects = results[2] as List;

      return {
        'totalEmployees': employees.length,
        'pendingRequests': leaveRequests.where((r) => r['status'] == 'PENDING').length,
        'activeProjects': projects.length,
      };
    } catch (e) {
      // Return a map with error indicators
      return {'totalEmployees': -1, 'pendingRequests': -1, 'activeProjects': -1};
    }
  }

  Future<void> _navigateAndRefresh(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final int currentUserId = widget.user['id'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh Data",
            onPressed: _loadDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome, Admin!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            _buildStatsRow(),
            const SizedBox(height: 32),

            _buildQuickActionsGrid(currentUserId),
            const SizedBox(height: 32),

            const Text(
              "Recent Activity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            _buildActivitySection(
              title: "Pending Leave Requests",
              future: _latestLeaveRequestsFuture,
              icon: Icons.time_to_leave,
              itemBuilder: (item) => ListTile(
                title: Text(item['employee']?['firstName'] ?? 'Unknown'),
                subtitle: Text("${item['leaveType']} • ${item['status']}"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _navigateAndRefresh(const LeaveApprovalPage()),
              ),
            ),
            const SizedBox(height: 16),

            _buildActivitySection(
              title: "Pending Registrations",
              future: _pendingUsersFuture,
              icon: Icons.person_add,
              itemBuilder: (item) => ListTile(
                title: Text("${item['firstName'] ?? ''} ${item['lastName'] ?? ''}"),
                subtitle: Text(item['email'] ?? 'No Email'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _navigateAndRefresh(const RegistrationApprovalPage()),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return FutureBuilder<Map<String, int>>(
      future: _statsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!['totalEmployees'] == -1) {
          return const Center(child: Text("Could not load stats."));
        }

        final stats = snapshot.data!;
        return Row(
          children: [
            _buildStatCard("Total Employees", stats['totalEmployees'].toString(), Icons.people, Colors.blue),
            const SizedBox(width: 12),
            _buildStatCard("Pending Leaves", stats['pendingRequests'].toString(), Icons.warning_amber_rounded, Colors.orange),
            const SizedBox(width: 12),
            _buildStatCard("Active Projects", stats['activeProjects'].toString(), Icons.work, Colors.green),
          ],
        );
      },
    );
  }

  Widget _buildQuickActionsGrid(int currentUserId) {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         const Text(
            "Quick Actions",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildActionCard(context, "Manage Employees", Icons.people_outline, Colors.indigo,
                      () => _navigateAndRefresh(EmployeeListPage(isAdmin: true, currentUserId: currentUserId))),
              _buildActionCard(context, "Departments", Icons.business, Colors.blue,
                      () => _navigateAndRefresh(const DepartmentsPage(isAdmin: true))),
              _buildActionCard(context, "All Teams", Icons.groups, Colors.teal,
                      () => _navigateAndRefresh(const AllTeamsPage(isAdmin: true))),
              _buildActionCard(context, "Projects & Tasks", Icons.task, Colors.purple,
                      () => _navigateAndRefresh(ProjectTaskPage(userId: currentUserId, userRole: 'ADMIN'))),
              _buildActionCard(context, "Leave Approvals", Icons.approval, Colors.orange,
                      () => _navigateAndRefresh(const LeaveApprovalPage())),
              _buildActionCard(context, "Registrations", Icons.person_add, Colors.green,
                      () => _navigateAndRefresh(const RegistrationApprovalPage())),
              _buildActionCard(context, "Advanced Search", Icons.search, Colors.blueGrey,
                      () => _navigateAndRefresh(SearchPage(currentUserId: currentUserId))),
              _buildActionCard(context, "Settings", Icons.settings, Colors.grey,
                      () => _navigateAndRefresh(const SettingsPage())),
            ],
          ),
       ],
     );
  }

  Widget _buildActivitySection({
    required String title,
    required Future<List<dynamic>> future,
    required Widget Function(dynamic item) itemBuilder,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[800])),
        const SizedBox(height: 8),
        FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No items to display."));
            }

            return Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.length > 3 ? 3 : snapshot.data!.length, // Show max 3 items
                itemBuilder: (context, index) {
                  return itemBuilder(snapshot.data![index]);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
