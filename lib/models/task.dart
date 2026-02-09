class Task {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String category;
  final bool isCompleted;
  final String userId;
  final String? activityType; // "Punctuated Activity" or null

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.category,
    this.isCompleted = false,
    required this.userId,
    this.activityType,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? category,
    bool? isCompleted,
    String? userId,
    String? activityType,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      userId: userId ?? this.userId,
      activityType: activityType ?? this.activityType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'category': category,
      'isCompleted': isCompleted,
      'userId': userId,
      'activityType': activityType,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    // Handle date parsing - backend returns "YYYY-MM-DDT00:00:00" format
    DateTime parseDate(dynamic dateValue) {
      if (dateValue is String) {
        try {
          return DateTime.parse(dateValue);
        } catch (e) {
          // Try parsing as date only
          try {
            return DateTime.parse('$dateValue 00:00:00');
          } catch (e2) {
            return DateTime.now();
          }
        }
      }
      return DateTime.now();
    }

    return Task(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      date: parseDate(json['date']),
      startTime: json['startTime']?.toString() ?? json['start_time']?.toString() ?? '00:00',
      endTime: json['endTime']?.toString() ?? json['end_time']?.toString() ?? '00:00',
      category: json['category'] ?? '',
      isCompleted: json['isCompleted'] == true || json['is_completed'] == 1 || json['is_completed'] == true,
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? 'user_1',
      activityType: json['activityType']?.toString() ?? json['activity_type']?.toString(),
    );
  }
}
