import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';

class RegistrationApprovalPage extends StatefulWidget {
  const RegistrationApprovalPage({super.key});

  @override
  State<RegistrationApprovalPage> createState() => _RegistrationApprovalPageState();
}

class _RegistrationApprovalPageState extends State<RegistrationApprovalPage> {
  late Future<List<dynamic>> _pendingUsersFuture;

  @override
  void initState() {
    super.initState();
    _pendingUsersFuture = ApiService.getPendingRegistrations();
  }

  void _approve(int userId) async {
    try {
      await ApiService.approveRegistration(userId);
      // Refresh the list after approval
      setState(() {
        _pendingUsersFuture = ApiService.getPendingRegistrations();
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User approved successfully!")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to approve user: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registration Approvals"),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _pendingUsersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No pending registrations."));
          }

          final users = snapshot.data!;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                title: Text("${user['firstName'] ?? ''} ${user['lastName'] ?? ''}"),
                subtitle: Text(user['email'] ?? 'No email'),
                trailing: ElevatedButton(
                  onPressed: () => _approve(user['id']),
                  child: const Text("Approve"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
