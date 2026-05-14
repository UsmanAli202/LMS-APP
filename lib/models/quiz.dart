import 'package:hive/hive.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      question: map['question'] as String,
      options: List<String>.from(map['options'] as List),
      correctAnswerIndex: map['correctAnswerIndex'] as int,
    );
  }
}

class Quiz extends HiveObject {
  final String id;
  final String title;
  final String description;
  final String courseId;
  final String? studentUsername; // null for teacher-created quizzes
  final String? teacherUsername; // teacher who created the quiz
  final List<QuizQuestion> questions;
  final DateTime createdAt;
  final DateTime? completedAt;
  final int? score;
  final int? totalQuestions;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.courseId,
    this.studentUsername,
    this.teacherUsername,
    required this.questions,
    required this.createdAt,
    this.completedAt,
    this.score,
    this.totalQuestions,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'courseId': courseId,
      'studentUsername': studentUsername,
      'teacherUsername': teacherUsername,
      'questions': questions.map((q) => q.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'score': score,
      'totalQuestions': totalQuestions,
    };
  }

  factory Quiz.fromMap(Map<String, dynamic> map) {
    return Quiz(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      courseId: map['courseId'] as String,
      studentUsername: map['studentUsername'] as String?,
      teacherUsername: map['teacherUsername'] as String?,
      questions: (map['questions'] as List)
          .map((q) => QuizQuestion.fromMap(q as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      score: map['score'] as int?,
      totalQuestions: map['totalQuestions'] as int?,
    );
  }
}

class QuizAdapter extends TypeAdapter<Quiz> {
  @override
  final int typeId = 3;

  @override
  Quiz read(BinaryReader reader) {
    return Quiz.fromMap(Map<String, dynamic>.from(reader.readMap()));
  }

  @override
  void write(BinaryWriter writer, Quiz obj) {
    writer.writeMap(obj.toMap());
  }
}

