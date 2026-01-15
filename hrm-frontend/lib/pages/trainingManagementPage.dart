import 'package:flutter/material.dart';
import 'package:hrm/services/api_service.dart';
import 'package:hrm/models/training_model.dart'; // Ensure this path is correct

class TrainingManagementPage extends StatefulWidget {
  final int employeeId;
  const TrainingManagementPage({super.key, required this.employeeId});

  @override
  State<TrainingManagementPage> createState() => _TrainingManagementPageState();
}

class _TrainingManagementPageState extends State<TrainingManagementPage> {
  late Future<List<Training>> _trainingsFuture;

  @override
  void initState() {
    super.initState();
    _loadTrainings();
  }

  void _loadTrainings() {
    setState(() {
      _trainingsFuture = ApiService.getTrainings(widget.employeeId);
    });
  }

  void _startTraining(int trainingId) async {
    try {
      await ApiService.startTraining(trainingId);
      _loadTrainings(); // Refresh UI
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Training Started!")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to start training: $e")));
    }
  }

  void _finishTraining(int trainingId) async {
    try {
      await ApiService.finishTraining(trainingId);
      _loadTrainings(); // Refresh UI
      // No navigation here, completion is handled in detail page
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to finish training: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Training Programs")),
      body: FutureBuilder<List<Training>>(
        future: _trainingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No training programs assigned. Request one from your profile."));
          }

          final trainings = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trainings.length,
            itemBuilder: (context, index) {
              final training = trainings[index];
              return _buildTrainingCard(training);
            },
          );
        },
      ),
    );
  }

  Widget _buildTrainingCard(Training training) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (training.status == 'COMPLETED') { // Assuming 'COMPLETED' is the status string from backend for finished
      statusColor = Colors.green;
      statusText = "Completed";
      statusIcon = Icons.check_circle;
    } else if (training.status == 'STARTED') {
      statusColor = Colors.orange;
      statusText = "In Progress";
      statusIcon = Icons.play_circle_filled;
    } else {
      statusColor = Colors.blue;
      statusText = "Available";
      statusIcon = Icons.info;
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    training.skillName, // Use skillName from Training model
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  avatar: Icon(statusIcon, size: 16, color: Colors.white),
                  label: Text(statusText, style: const TextStyle(color: Colors.white)),
                  backgroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("Status: $statusText"), // Or any other details
            const SizedBox(height: 16),
            if (training.status == 'NOT_STARTED')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _startTraining(training.id),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text("Start Training"),
                ),
              )
            else if (training.status == 'STARTED')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TrainingDetailPage(
                          training: training,
                          onComplete: () => _finishTraining(training.id),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: const Text("Continue Training"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TrainingDetailPage extends StatefulWidget {
  final Training training;
  final VoidCallback onComplete;

  const TrainingDetailPage({
    super.key,
    required this.training,
    required this.onComplete,
  });

  @override
  State<TrainingDetailPage> createState() => _TrainingDetailPageState();
}

class _TrainingDetailPageState extends State<TrainingDetailPage> {
  bool _isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.training.skillName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.training.skillName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Training Content',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'This is a template training content. Here you would have:',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    _buildBulletPoint('Video lessons'),
                    _buildBulletPoint('Reading materials'),
                    _buildBulletPoint('Interactive exercises'),
                    _buildBulletPoint('Quizzes and assessments'),
                    const SizedBox(height: 20),
                    const Text(
                      'Complete all modules and pass the final assessment to finish this training.',
                      style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (!_isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isCompleted = true;
                    });
                    // Show completion message
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Training marked as complete!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    // Call the completion callback after a delay
                    Future.delayed(const Duration(seconds: 2), () {
                      widget.onComplete();
                      Navigator.pop(context);
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Finish Training',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 64,
                      color: Colors.green,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'You have completed this training!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'The skill has been added to your Skills Management page.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
