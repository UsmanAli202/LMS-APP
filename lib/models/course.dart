import 'package:hive/hive.dart';

class Course extends HiveObject {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final double rating;
  final int students;
  final String duration;
  final String category;
  final String imageUrl;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.rating,
    required this.students,
    required this.duration,
    required this.category,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'instructor': instructor,
      'rating': rating,
      'students': students,
      'duration': duration,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      instructor: map['instructor'] as String,
      rating: (map['rating'] as num).toDouble(),
      students: map['students'] as int,
      duration: map['duration'] as String,
      category: map['category'] as String,
      imageUrl: map['imageUrl'] as String,
    );
  }
}

class CourseAdapter extends TypeAdapter<Course> {
  @override
  final int typeId = 1;

  @override
  Course read(BinaryReader reader) {
    return Course.fromMap(Map<String, dynamic>.from(reader.readMap()));
  }

  @override
  void write(BinaryWriter writer, Course obj) {
    writer.writeMap(obj.toMap());
  }
}

