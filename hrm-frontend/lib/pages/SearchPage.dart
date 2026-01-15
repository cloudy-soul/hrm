import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'EmployeeProfilePage.dart'; // For navigation

class SearchPage extends StatefulWidget {
  final int currentUserId; // ID of the logged-in user
  const SearchPage({super.key, required this.currentUserId});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  String _searchFilter = 'Name'; // Default filter

  void _performSearch() async {
    if (_searchController.text.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      List<dynamic> results;
      results = await ApiService.searchEmployees(_searchController.text);

      setState(() {
        _searchResults = results;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Search failed: ${e.toString()}")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Advanced Search"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text("Filter by: "),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _searchFilter,
                      items: ["Name", "Department", "Job Title"].map((String value) {
                        return DropdownMenuItem<String>(value: value, child: Text(value));
                      }).toList(),
                      onChanged: (newValue) => setState(() => _searchFilter = newValue!),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: "Search $_searchFilter...",
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch();
                      },
                    ),
                  ),
                  onSubmitted: (value) => _performSearch(),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? const Center(child: Text("No results found."))
                : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final item = _searchResults[index];
                return _buildEmployeeTile(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeTile(Map<String, dynamic> employee) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text("${employee['firstName'] ?? ''} ${employee['lastName'] ?? ''}"),
      subtitle: Text(employee['position'] ?? 'N/A'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => EmployeeProfilePage(employeeId: employee['id'] as int, currentUserId: widget.currentUserId, userRole: 'ADMIN'),
          ),
        );
      },
    );
  }
}
