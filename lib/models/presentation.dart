import 'package:hive/hive.dart';

class Presentation extends HiveObject {
  final String id;
  final String title;
  final String description;
  final String courseId;
  final String studentUsername;
  final DateTime uploadedDate;
  final String? filePath;
  final String? notes;

  Presentation({
    required this.id,
    required this.title,
    required this.description,
    required this.courseId,
    required this.studentUsername,
    required this.uploadedDate,
    this.filePath,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'courseId': courseId,
      'studentUsername': studentUsername,
      'uploadedDate': uploadedDate.toIso8601String(),
      'filePath': filePath,
      'notes': notes,
    };
  }

  factory Presentation.fromMap(Map<String, dynamic> map) {
    return Presentation(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      courseId: map['courseId'] as String,
      studentUsername: map['studentUsername'] as String,
      uploadedDate: DateTime.parse(map['uploadedDate'] as String),
      filePath: map['filePath'] as String?,
      notes: map['notes'] as String?,
    );
  }
}

class PresentationAdapter extends TypeAdapter<Presentation> {
  @override
  final int typeId = 4;

  @override
  Presentation read(BinaryReader reader) {
    return Presentation.fromMap(Map<String, dynamic>.from(reader.readMap()));
  }

  @override
  void write(BinaryWriter writer, Presentation obj) {
    writer.writeMap(obj.toMap());
  }
}

