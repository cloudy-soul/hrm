import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:hrm/services/api_service.dart';
import 'ChangePasswordPage.dart';
import 'package:hrm/models/employee_model.dart'; // Import the model

class EmployeeProfilePage extends StatefulWidget {
  final int employeeId;
  final int currentUserId; // ID of the user viewing the page
  final String userRole; // ADDED: Role of the logged-in user

  const EmployeeProfilePage({
    super.key, required this.employeeId,
    required this.currentUserId,
    required this.userRole});

  @override
  State<EmployeeProfilePage> createState() => _EmployeeProfilePageState();
}

class _EmployeeProfilePageState extends State<EmployeeProfilePage> {
  ImagePicker imagePicker = ImagePicker();
  File? file;

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  Employee? _employeeData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    if (widget.employeeId == 0) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final Employee data = await ApiService.getEmployeeProfile(widget.employeeId);
      setState(() {
        _employeeData = data;
        _firstNameController.text = data.firstName;
        _lastNameController.text = data.lastName;
        _emailController.text = data.email;
        _phoneController.text = data.position ?? ''; // Use a valid property
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error loading profile: ${e.toString()}"))
        );
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> useCamera(ImageSource source) async {
    final XFile? pickedFile = await imagePicker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        file = File(pickedFile.path);
      });
    }
  }

  void _saveChanges() async {
    final updatedData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'phone': _phoneController.text,
      'account': {
        'email': _emailController.text,
      }
    };

    try {
      // UPDATED: Use the correct API endpoint based on user role
      if (widget.userRole == 'ADMIN') {
        await ApiService.updateEmployee(widget.employeeId, updatedData);
      } else {
        await ApiService.updateEmployeeProfile(widget.employeeId, updatedData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Changes saved successfully!")),
        );
        _fetchProfile(); // Refresh profile after saving
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save changes: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && widget.employeeId != 0) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Employee Profile"),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),

            // Personal Information Card
            _buildClickableCard(
              context,
              icon: Icons.person_outline,
              iconColor: Colors.blue,
              title: "Personal Information",
              subtitle: "View and edit your personal details",
              onTap: () => _showPersonalInfoModal(context),
            ),

            // Skills Management Card
            _buildClickableCard(
              context,
              icon: Icons.code,
              iconColor: Colors.green,
              title: "Skills Management",
              subtitle: "View and manage your skills",
              onTap: () => _navigateToSkills(context),
            ),

            // Training Programs Card
            _buildClickableCard(
              context,
              icon: Icons.school,
              iconColor: Colors.orange,
              title: "Training Programs",
              subtitle: "Manage your training progress",
              onTap: () => _navigateToTraining(context),
            ),

            // Documents Card
            _buildClickableCard(
              context,
              icon: Icons.description,
              iconColor: Colors.purple,
              title: "Documents",
              subtitle: "View your employment documents",
              onTap: () => _navigateToDocuments(context),
            ),

            // Task Calendar Card
            _buildClickableCard(
              context,
              icon: Icons.calendar_today,
              iconColor: Colors.red,
              title: "Task Calendar",
              subtitle: "View your tasks and schedule",
              onTap: () => _navigateToCalendar(context),
            ),

            // Projects & Tasks Card
            _buildClickableCard(
              context,
              icon: Icons.work,
              iconColor: Colors.teal,
              title: "Projects & Tasks",
              subtitle: "Manage your projects and assigned tasks",
              onTap: () => _navigateToProjects(context),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveChanges,
        label: const Text("Save Changes"),
        icon: const Icon(Icons.save),
      ),
    );
  }

  // ========== NAVIGATION METHODS ==========

  void _showPersonalInfoModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: _buildPersonalInfoContent(),
            );
          },
        ),
      ),
    );
  }

  void _navigateToSkills(BuildContext context) {
    Navigator.pushNamed(context, '/SkillsManagementPage', arguments: {
      'employeeId': widget.employeeId,
    });
  }

  void _navigateToTraining(BuildContext context) {
    Navigator.pushNamed(context, '/trainingManagementPage', arguments: {
      'employeeId': widget.employeeId,
    });
  }

  void _navigateToDocuments(BuildContext context) {
    Navigator.pushNamed(context, '/documentsManagementPage', arguments: {
      'employeeId': widget.employeeId,
    });
  }

  void _navigateToCalendar(BuildContext context) {
    Navigator.pushNamed(
      context,
      '/tasks',
      arguments: widget.employeeId,
    );
  }

  void _navigateToProjects(BuildContext context) {
    // UPDATED: Pass the correct user role
    Navigator.pushNamed(context, '/projects', arguments: {
      'userId': widget.employeeId,
      'userRole': widget.userRole,
    });
  }

  // ========== UI COMPONENTS ==========

  Widget _buildClickableCard(
      BuildContext context, {
        required IconData icon,
        required Color iconColor,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
      }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 3),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey,
                  backgroundImage: file != null ? FileImage(file!) : null,
                  child: file == null
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.photo_library, size: 20),
                  color: Colors.white,
                  onPressed: () => useCamera(ImageSource.gallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "${_firstNameController.text} ${_lastNameController.text}",
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _employeeData?.position ?? "Employee",
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            _employeeData?.departmentName ?? "Department",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoContent() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Personal Information",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildSectionTitle("Contact Information"),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildTextField("First Name", _firstNameController)),
              const SizedBox(width: 16),
              Expanded(child: _buildTextField("Last Name", _lastNameController)),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField("Email", _emailController, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          _buildTextField("Phone", _phoneController, keyboardType: TextInputType.phone),

          const SizedBox(height: 32),
          _buildSectionTitle("Employment Details"),
          const SizedBox(height: 16),
          _buildReadOnlyField("Department",_employeeData?.departmentName ?? ""),
          const SizedBox(height: 16),
          _buildReadOnlyField("Team", _employeeData?.teamName ?? ""),
          const SizedBox(height: 16),
          _buildReadOnlyField("Hire Date", _employeeData?.hireDate ?? ""),
          // --- CHANGE PASSWORD BUTTON ---
          if (widget.employeeId == widget.currentUserId) // Only show for the user themselves
            TextButton.icon(
              icon: const Icon(Icons.lock_outline),
              label: const Text("Change Password"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChangePasswordPage(
                      userId: widget.employeeId,
                      isSelfChange: true,
                      isAdminUser: false,
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _saveChanges();
                Navigator.pop(context);
              },
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text("Save Changes", style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return TextField(
      enabled: false,
      controller: TextEditingController(text: value),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
    );
  }
}
