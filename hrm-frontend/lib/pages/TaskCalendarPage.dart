import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:table_calendar/table_calendar.dart';

class TaskCalendarPage extends StatefulWidget {
  final int userId;
  const TaskCalendarPage({super.key, required this.userId});

  @override
  State<TaskCalendarPage> createState() => _TaskCalendarPageState();
}

class _TaskCalendarPageState extends State<TaskCalendarPage> {
  late Future<Map<String, dynamic>> _calendarDataFuture;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<dynamic>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _calendarDataFuture = _loadCalendarData();
    _calendarDataFuture.then((data) {
      if (mounted) {
        _processCalendarData(data);
      }
    });
  }

  Future<Map<String, dynamic>> _loadCalendarData() async {
    try {
      return await ApiService.getCalendarData(widget.userId);
    } catch (e) {
      // Return empty data structure on error
      return {'tasks': [], 'leaves': []};
    }
  }

  void _processCalendarData(Map<String, dynamic> data) {
    final Map<DateTime, List<dynamic>> events = {};

    // Process tasks
    final tasks = data['tasks'] as List? ?? [];
    for (var task in tasks) {
      if (task['dueDate'] != null) {
        try {
          final dueDate = DateTime.parse(task['dueDate']);
          final day = DateTime(dueDate.year, dueDate.month, dueDate.day);

          if (!events.containsKey(day)) {
            events[day] = [];
          }

          events[day]!.add({
            'type': 'task',
            'title': task['title'] ?? 'Untitled Task',
            'description': task['description'] ?? '',
            'dueDate': task['dueDate'],
            'status': task['status'] ?? 'Pending',
            'project': task['project']?['name'] ?? 'No Project',
          });
        } catch (e) {
          // Skip invalid dates
        }
      }
    }

    // Process leave requests
    final leaves = data['leaves'] as List? ?? [];
    for (var leave in leaves) {
      try {
        final startDate = DateTime.parse(leave['startDate']);
        final endDate = DateTime.parse(leave['endDate']);

        // Create events for each day of leave
        for (var date = startDate;
        date.isBefore(endDate.add(const Duration(days: 1)));
        date = date.add(const Duration(days: 1))) {
          final day = DateTime(date.year, date.month, date.day);

          if (!events.containsKey(day)) {
            events[day] = [];
          }

          events[day]!.add({
            'type': 'leave',
            'title': 'Leave: ${leave['leaveType'] ?? 'Leave'}',
            'description': leave['reason'] ?? '',
            'startDate': leave['startDate'],
            'endDate': leave['endDate'],
            'status': leave['status'] ?? 'Pending',
            'leaveType': leave['leaveType'] ?? 'Annual',
          });
        }
      } catch (e) {
        // Skip invalid dates
      }
    }

    setState(() {
      _events = events;
    });
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _events[key] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });
    }
  }

  Widget _buildEventItem(dynamic event) {
    final isTask = event['type'] == 'task';
    final color = isTask ? Colors.blue : Colors.green;
    final icon = isTask ? Icons.task : Icons.leave_bags_at_home;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          event['title'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event['description'].isNotEmpty)
              Text(
                event['description'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            if (isTask)
              Text(
                'Project: ${event['project']} • Due: ${event['dueDate']?.toString().substring(0, 10) ?? 'No date'}',
                style: const TextStyle(fontSize: 12),
              )
            else
              Text(
                '${event['startDate']?.toString().substring(0, 10) ?? ''} to ${event['endDate']?.toString().substring(0, 10) ?? ''}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Chip(
          label: Text(
            event['status'],
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          backgroundColor: event['status'] == 'Completed' || event['status'] == 'Approved'
              ? Colors.green
              : event['status'] == 'Pending'
              ? Colors.orange
              : Colors.red,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Calendar"),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _calendarDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    "Failed to load calendar data",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(snapshot.error.toString()),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _calendarDataFuture = _loadCalendarData();
                      });
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("No calendar data available"));
          }

          final selectedEvents = _getEventsForDay(_selectedDay ?? _focusedDay);

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: _onDaySelected,
                eventLoader: _getEventsForDay,
                calendarFormat: _calendarFormat,
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Colors.blueAccent,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: Colors.orangeAccent,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  selectedTextStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                headerStyle: HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: true,
                  formatButtonDecoration: BoxDecoration(
                    border: Border.all(color: Colors.blue),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  formatButtonTextStyle: const TextStyle(color: Colors.blue),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text("Tasks"),
                    const SizedBox(width: 16),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text("Leaves"),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: selectedEvents.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_note, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        "No events for selected date",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: selectedEvents.length,
                  itemBuilder: (context, index) {
                    return _buildEventItem(selectedEvents[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
