import 'package:hive/hive.dart';

class Assignment extends HiveObject {
  final String id;
  final String title;
  final String description;
  final String courseId;
  final String? studentUsername; // null for teacher-created assignments
  final String? teacherUsername; // teacher who created the assignment
  final DateTime dueDate;
  final DateTime? submittedDate;
  final String? filePath;
  final String status; // 'pending', 'submitted', 'graded'
  final String? grade;
  final String? feedback;

  Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.courseId,
    this.studentUsername,
    this.teacherUsername,
    required this.dueDate,
    this.submittedDate,
    this.filePath,
    this.status = 'pending',
    this.grade,
    this.feedback,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'courseId': courseId,
      'studentUsername': studentUsername,
      'teacherUsername': teacherUsername,
      'dueDate': dueDate.toIso8601String(),
      'submittedDate': submittedDate?.toIso8601String(),
      'filePath': filePath,
      'status': status,
      'grade': grade,
      'feedback': feedback,
    };
  }

  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      courseId: map['courseId'] as String,
      studentUsername: map['studentUsername'] as String?,
      teacherUsername: map['teacherUsername'] as String?,
      dueDate: DateTime.parse(map['dueDate'] as String),
      submittedDate: map['submittedDate'] != null
          ? DateTime.parse(map['submittedDate'] as String)
          : null,
      filePath: map['filePath'] as String?,
      status: map['status'] as String? ?? 'pending',
      grade: map['grade'] as String?,
      feedback: map['feedback'] as String?,
    );
  }
}

class AssignmentAdapter extends TypeAdapter<Assignment> {
  @override
  final int typeId = 2;

  @override
  Assignment read(BinaryReader reader) {
    return Assignment.fromMap(Map<String, dynamic>.from(reader.readMap()));
  }

  @override
  void write(BinaryWriter writer, Assignment obj) {
    writer.writeMap(obj.toMap());
  }
}

