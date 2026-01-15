import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/widgets/LeaveRequestItem.dart';

class LeaveApprovalPage extends StatefulWidget {
  const LeaveApprovalPage({super.key});

  @override
  State<LeaveApprovalPage> createState() => _LeaveApprovalPageState();
}

class _LeaveApprovalPageState extends State<LeaveApprovalPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<dynamic>> _leaveRequestsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Corrected to use the admin-specific endpoint
    _leaveRequestsFuture = ApiService.getAdminLeaveRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _processRequest(int id, String newStatus) async {
    try {
      if (newStatus == 'APPROVED') {
        await ApiService.approveLeaveRequest(id);
      } else {
        await ApiService.rejectLeaveRequest(id);
      }
      // Refresh the list after processing
      setState(() {
        _leaveRequestsFuture = ApiService.getAdminLeaveRequests();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Request ${newStatus.toLowerCase()} successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to process request: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leave Approvals"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Pending"),
            Tab(text: "Approved"),
            Tab(text: "Rejected"),
            Tab(text: "All"),
          ],
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _leaveRequestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No leave requests found."));
          }

          final allRequests = snapshot.data!;

          return TabBarView(
            controller: _tabController,
            children: [
              _buildRequestList(allRequests.where((r) => r['status'] == 'PENDING').toList()),
              _buildRequestList(allRequests.where((r) => r['status'] == 'APPROVED').toList()),
              _buildRequestList(allRequests.where((r) => r['status'] == 'REJECTED').toList()),
              _buildRequestList(allRequests),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRequestList(List<dynamic> requests) {
    if (requests.isEmpty) {
      return const Center(child: Text("No requests in this category."));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        // The backend should ideally provide the employee's name directly.
        // If not, you might need to fetch it based on req['employeeId']
        final employeeName = req['employee']?['firstName'] != null 
            ? "${req['employee']['firstName']} ${req['employee']['lastName']}" 
            : "Employee ID: ${req['employeeId']}";
            
        return LeaveRequestItem(
          employeeName: employeeName,
          leaveType: req['leaveType'] ?? 'N/A', 
          dateRange: "${req['startDate']} - ${req['endDate']}",
          reason: req['reason'] ?? 'N/A',
          status: req['status'] ?? 'N/A',
          showAdminActions: true, // ADDED: Always show buttons on this page
          onApprove: () => _processRequest(req['id'], 'APPROVED'),
          onReject: () => _processRequest(req['id'], 'REJECTED'),
        );
      },
    );
  }
}
