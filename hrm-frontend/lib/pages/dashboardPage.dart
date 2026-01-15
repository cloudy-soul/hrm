import 'package:flutter/material.dart';
import 'EmployeeProfilePage.dart';
import 'ProjectTaskPage.dart'; 
import 'TeamManagementPage.dart';
import 'LeaveRequestPage.dart';
import 'EmployeeListPage.dart';
import 'SettingsPage.dart';
import 'loginPage.dart';

class DashboardPage extends StatelessWidget {
  final Map<String, dynamic> user;
  const DashboardPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final String userName = user['firstName'] ?? 'User';
    final int userId = user['id'] ?? 0;
    final String userRole = user['role'] ?? 'EMPLOYEE'; // Extract user role

    final List<Map<String, dynamic>> mainFeatures = [
      {'title': 'My Profile', 'icon': Icons.person_rounded, 'color': const Color(0xFFFFADAD), 'page': EmployeeProfilePage(employeeId: userId, currentUserId: userId, userRole: userRole)},
      {'title': 'My Team', 'icon': Icons.group_rounded, 'color': const Color(0xFFB3E6B5),'page': TeamManagementPage(employeeId: userId, userRole: userRole)},
      {'title': 'My Projects', 'icon': Icons.folder_copy_rounded, 'color': const Color(0xFFBDB2FF), 'page': ProjectTaskPage(userId: userId, userRole: userRole)}, 
      {'title': 'Leave', 'icon': Icons.time_to_leave_rounded, 'color': const Color(0xFFCAFFBF), 'page': LeaveRequestPage(employeeId: userId)},
    ];

    final List<Map<String, dynamic>> secondaryFeatures = [
      {'title': 'Company Directory', 'icon': Icons.contacts_rounded, 'page': EmployeeListPage(currentUserId: userId, isAdmin: userRole == 'ADMIN')},
      {'title': 'Settings', 'icon': Icons.settings_rounded, 'page': const SettingsPage()},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome back,",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.grey.shade600),
                  ),
                  Text(
                    userName,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(
              height: 220, 
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: mainFeatures.length,
                itemBuilder: (context, index) {
                  final feature = mainFeatures[index];
                  return _buildCarouselCard(context, feature);
                },
              ),
            ),
            
            const SizedBox(height: 24),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                "More Actions",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: secondaryFeatures.length,
              itemBuilder: (context, index) {
                final feature = secondaryFeatures[index];
                return _buildListTile(context, feature);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselCard(BuildContext context, Map<String, dynamic> feature) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => feature['page'])),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: feature['color'] ?? Colors.pinkAccent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: (feature['color'] ?? Colors.grey),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(feature['icon'], size: 48, color: Colors.white),
            const Spacer(),
            Text(
              feature['title'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, Map<String, dynamic> feature) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        leading: Icon(feature['icon'], color: Theme.of(context).colorScheme.primary),
        title: Text(
          feature['title'],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => feature['page'])),
      ),
    );
  }
}
