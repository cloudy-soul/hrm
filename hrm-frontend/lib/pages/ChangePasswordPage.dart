import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';

class ChangePasswordPage extends StatefulWidget {
  final int userId;
  final bool isAdminReset; // True if an admin is resetting another user's password
  final bool isSelfChange; // True if the user is changing their own password
  final bool isAdminUser;  // True if the logged-in user is an admin

  const ChangePasswordPage({
    super.key,
    required this.userId,
    this.isAdminReset = false,
    this.isSelfChange = true,
    this.isAdminUser = false,
  });

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.isAdminReset) {
        // Admin resetting another user's password
        await ApiService.adminResetUserPassword(widget.userId, _newPasswordController.text);
      } else if (widget.isSelfChange) {
        if (widget.isAdminUser) {
          // Admin changing their own password
          await ApiService.adminChangeOwnPassword(widget.userId, _currentPasswordController.text, _newPasswordController.text);
        } else {
          // Employee changing their own password
          await ApiService.employeeChangeOwnPassword(widget.userId, _currentPasswordController.text, _newPasswordController.text);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password changed successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to change password: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdminReset ? "Reset User Password" : "Change Password"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (!widget.isAdminReset) ...[
                TextFormField(
                  controller: _currentPasswordController,
                  decoration: const InputDecoration(labelText: "Current Password"),
                  obscureText: true,
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _newPasswordController,
                decoration: const InputDecoration(labelText: "New Password"),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Required";
                  if (v.length < 8) return "Must be at least 8 characters";
                  // Add more validation regex here if needed (uppercase, number, etc.)
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(widget.isAdminReset ? "Reset Password" : "Change Password"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
