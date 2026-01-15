import 'package:flutter/material.dart';

class EmployeeCard extends StatelessWidget {
  final String name;
  final String role;
  final String department;
  final bool isActive;
  final String imageUrl;
  final VoidCallback? onEdit;
  final VoidCallback? onViewProfile;
  final VoidCallback? onDeactivate;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectionChanged;

  const EmployeeCard({
    super.key,
    required this.name,
    required this.role,
    required this.department,
    required this.isActive,
    this.imageUrl = "",
    this.onEdit,
    this.onViewProfile,
    this.onDeactivate,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected ? const BorderSide(color: Colors.blue, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onViewProfile,
        onLongPress: () {
          if (onSelectionChanged != null) {
            onSelectionChanged!(!isSelected);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              if (onSelectionChanged != null)
                Checkbox(
                  value: isSelected,
                  onChanged: onSelectionChanged,
                ),
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                    child: imageUrl.isEmpty
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : "?",
                            style: TextStyle(fontSize: 20, color: Colors.grey.shade700),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isActive ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        department,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'Edit':
                      onEdit?.call();
                      break;
                    case 'View Profile':
                      onViewProfile?.call();
                      break;
                    case 'Deactivate':
                      onDeactivate?.call();
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'Edit',
                    child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')]),
                  ),
                  const PopupMenuItem<String>(
                    value: 'View Profile',
                    child: Row(children: [Icon(Icons.person, size: 18), SizedBox(width: 8), Text('View Profile')]),
                  ),
                  const PopupMenuItem<String>(
                    value: 'Deactivate',
                    child: Row(children: [Icon(Icons.block, size: 18, color: Colors.red), SizedBox(width: 8), Text('Deactivate', style: TextStyle(color: Colors.red))]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
