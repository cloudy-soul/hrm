import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/models/employee_model.dart';

class SkillsManagementPage extends StatefulWidget {
  final int employeeId;
  final String? newSkill; // Optional parameter for new skills from training
  const SkillsManagementPage({super.key, required this.employeeId, this.newSkill});

  @override
  State<SkillsManagementPage> createState() => _SkillsManagementPageState();
}

class _SkillsManagementPageState extends State<SkillsManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<Employee> _employeeFuture;
  List<Map<String, dynamic>> _mySkills = []; // Will be populated from API
  final List<String> _suggestedSkills = [
    'Python',
    'React Native',
    'Kotlin',
    'Swift',
    'SQL',
    'Git',
    'Flutter',
    'Dart',
    'Java',
    'JavaScript',
    'TypeScript',
    'React',
    'Vue.js',
    'Node.js',
    'AWS',
    'Docker',
    'Kubernetes',
    'Firebase',
  ];
  List<String> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();
    _employeeFuture = _fetchEmployee();
    _employeeFuture.then((employee) {
      if (mounted) {
        _updateSkillsFromEmployee(employee);
      }
    });
    _filteredSuggestions = List.from(_suggestedSkills);
    _searchController.addListener(_filterSuggestions);

    // Add new skill if provided from training completion
    if (widget.newSkill != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _addSkillFromTraining(widget.newSkill!);
      });
    }
  }

  Future<Employee> _fetchEmployee() async {
    return await ApiService.getEmployeeProfile(widget.employeeId);
  }

  void _updateSkillsFromEmployee(Employee employee) {
    // Convert employee skills to the format used in this widget
    setState(() {
      _mySkills = employee.skills.map((skillName) {
        // Default level is 1 (Beginner) for skills from API
        return {'name': skillName, 'level': 1, 'source': 'api'};
      }).toList();

      // Also add mock skills to show the UI functionality
      // In a real app, you would only use API data
      if (_mySkills.isEmpty) {
        _mySkills = [
          {'name': 'Flutter', 'level': 3, 'source': 'mock'},
          {'name': 'Dart', 'level': 3, 'source': 'mock'},
          {'name': 'Java', 'level': 2, 'source': 'mock'},
        ];
      }

      // Update filtered suggestions
      _filterSuggestions();
    });
  }

  void _filterSuggestions() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSuggestions = _suggestedSkills
          .where((skill) => skill.toLowerCase().contains(query))
          .where((skill) => !_mySkills.any((s) => s['name'] == skill))
          .toList();
    });
  }

  Future<void> _addSkill(String skillName, {int level = 1}) async {
    try {
      // Call API to add skill
      await ApiService.addEmployeeSkill(widget.employeeId, skillName, level);

      // Update local state
      setState(() {
        if (!_mySkills.any((s) => s['name'] == skillName)) {
          _mySkills.add({'name': skillName, 'level': level, 'source': 'user'});
          _filterSuggestions();
        }
      });

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added skill: $skillName')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add skill: ${e.toString()}')),
        );
      }
    }
  }

  void _addSkillFromTraining(String skillName) {
    // This is called when a training is completed
    if (!_mySkills.any((s) => s['name'] == skillName)) {
      _addSkill(skillName, level: 3); // Training completion gives expert level
    }
  }

  Future<void> _removeSkill(String skillName) async {
    try {
      // Call API to remove skill
      await ApiService.removeEmployeeSkill(widget.employeeId, skillName);

      // Update local state
      setState(() {
        _mySkills.removeWhere((s) => s['name'] == skillName);
        _filterSuggestions();
      });

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed skill: $skillName')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove skill: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _updateSkillLevel(String skillName, int newLevel) async {
    try {
      // Call API to update skill level
      await ApiService.updateEmployeeSkillLevel(widget.employeeId, skillName, newLevel);

      // Update local state
      setState(() {
        final skill = _mySkills.firstWhere((s) => s['name'] == skillName);
        skill['level'] = newLevel;
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update skill level: ${e.toString()}')),
        );
      }
    }
  }

  void _showAddCustomSkillDialog() {
    final TextEditingController customSkillController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Custom Skill"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: customSkillController,
              decoration: const InputDecoration(
                labelText: "Skill Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text("Select Proficiency Level:"),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLevelButton(1, "Beginner"),
                _buildLevelButton(2, "Intermediate"),
                _buildLevelButton(3, "Expert"),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (customSkillController.text.isNotEmpty) {
                final level = _selectedLevel ?? 1;
                _addSkill(customSkillController.text.trim(), level: level);
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  int? _selectedLevel = 1;

  Widget _buildLevelButton(int level, String label) {
    return Column(
      children: [
        IconButton(
          icon: Icon(
            Icons.star,
            color: _selectedLevel == level ? Colors.amber : Colors.grey,
            size: 30,
          ),
          onPressed: () {
            setState(() {
              _selectedLevel = level;
            });
          },
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showSkillLevelDialog(String skillName, int currentLevel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Update $skillName Level"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select new proficiency level:"),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLevelUpdateButton(skillName, 1, "Beginner", currentLevel),
                _buildLevelUpdateButton(skillName, 2, "Intermediate", currentLevel),
                _buildLevelUpdateButton(skillName, 3, "Expert", currentLevel),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelUpdateButton(String skillName, int level, String label, int currentLevel) {
    return GestureDetector(
      onTap: () {
        _updateSkillLevel(skillName, level);
        Navigator.pop(context);
      },
      child: Column(
        children: [
          Icon(
            Icons.star,
            color: level == currentLevel ? Colors.amber : Colors.grey,
            size: 40,
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
          if (level == currentLevel)
            const Text("(Current)", style: TextStyle(fontSize: 10, color: Colors.green)),
        ],
      ),
    );
  }

  Future<void> _saveAllSkills() async {
    try {
      // Call API to save all skills
      await ApiService.saveEmployeeSkills(widget.employeeId, _mySkills);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Skills saved successfully!")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save skills: ${e.toString()}")),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Employee>(
      future: _employeeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text("My Skills & Expertise")),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text("My Skills & Expertise")),
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text("My Skills & Expertise"),
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: "Search skills to add...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Current Skills Section
                      const Text(
                        "Current Skills",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (_mySkills.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              "No skills yet. Add some skills or complete trainings!",
                              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: _mySkills.map((skill) {
                            return Chip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => _showSkillLevelDialog(skill['name'], skill['level']),
                                    child: Text(
                                      "${skill['name']} ${_getStars(skill['level'])}",
                                    ),
                                  ),
                                  if (skill['source'] == 'api')
                                    const Padding(
                                      padding: EdgeInsets.only(left: 4),
                                      child: Icon(Icons.cloud_done, size: 14, color: Colors.green),
                                    ),
                                ],
                              ),
                              deleteIcon: const Icon(Icons.close, size: 18),
                              onDeleted: () => _removeSkill(skill['name']),
                              backgroundColor: Colors.blue.shade50,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(color: Colors.blue.shade200),
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 24),

                      // Available Skills Section
                      const Text(
                        "Available Skills",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (_filteredSuggestions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              "No more skills to add. Try searching or add a custom skill.",
                              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredSuggestions.length,
                          itemBuilder: (context, index) {
                            final skill = _filteredSuggestions[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(skill),
                                trailing: ElevatedButton.icon(
                                  onPressed: () => _addSkill(skill),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text("Add"),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 16),

                      // Add Custom Skill Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _showAddCustomSkillDialog,
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text("Add Custom Skill"),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _saveAllSkills,
            label: const Text('Save Skills'),
            icon: const Icon(Icons.save),
          ),
        );
      },
    );
  }

  String _getStars(int level) {
    switch (level) {
      case 1:
        return '★☆☆';
      case 2:
        return '★★☆';
      case 3:
        return '★★★';
      default:
        return '';
    }
  }
}
