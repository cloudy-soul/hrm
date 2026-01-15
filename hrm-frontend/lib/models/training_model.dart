class Training {
  final int id;
  final String skillName;
  final String status;
  final String? startDate;
  final String? completionDate;

  Training({
    required this.id,
    required this.skillName,
    required this.status,
    this.startDate,
    this.completionDate,
  });

  factory Training.fromJson(Map<String, dynamic> json) {
    // Handle both plain string and nested object for status
    final statusValue = json['status'];
    String finalStatus;
    if (statusValue is Map) {
      finalStatus = statusValue['name'] ?? 'UNKNOWN';
    } else {
      finalStatus = statusValue ?? 'UNKNOWN';
    }

    return Training(
      id: json['id'],
      skillName: json['skill']?['name'] ?? 'Unnamed Skill', // Updated to match potential nested skill object
      status: finalStatus,
      startDate: json['startDate'],
      completionDate: json['completionDate'],
    );
  }
}
