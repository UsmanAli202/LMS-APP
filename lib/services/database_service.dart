import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../models/assignment.dart';
import '../models/quiz.dart';
import '../models/presentation.dart';

class DatabaseService {
  static const String _userBoxName = 'users';
  static const String _courseBoxName = 'courses';
  static const String _currentUserBoxName = 'currentUser';
  static const String _assignmentBoxName = 'assignments';
  static const String _quizBoxName = 'quizzes';
  static const String _presentationBoxName = 'presentations';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(CourseAdapter());
    Hive.registerAdapter(AssignmentAdapter());
    Hive.registerAdapter(QuizAdapter());
    Hive.registerAdapter(PresentationAdapter());
  }

  // User operations
  static Future<void> registerUser(User user) async {
    final box = await Hive.openBox<User>(_userBoxName);
    await box.put(user.username, user);
  }

  static Future<User?> loginUser(String username, String password) async {
    final box = await Hive.openBox<User>(_userBoxName);
    final user = box.get(username);
    
    if (user != null && user.password == password) {
      // Store current user
      final currentUserBox = await Hive.openBox<String>(_currentUserBoxName);
      await currentUserBox.put('username', username);
      return user;
    }
    return null;
  }

  static Future<User?> getCurrentUser() async {
    final currentUserBox = await Hive.openBox<String>(_currentUserBoxName);
    final username = currentUserBox.get('username');
    
    if (username != null) {
      final userBox = await Hive.openBox<User>(_userBoxName);
      return userBox.get(username);
    }
    return null;
  }

  static Future<void> logout() async {
    final currentUserBox = await Hive.openBox<String>(_currentUserBoxName);
    await currentUserBox.delete('username');
  }

  // Course operations
  static Future<void> addCourse(Course course) async {
    final box = await Hive.openBox<Course>(_courseBoxName);
    await box.put(course.id, course);
  }

  static Future<List<Course>> getAllCourses() async {
    final box = await Hive.openBox<Course>(_courseBoxName);
    return box.values.toList();
  }

  static Future<Course?> getCourse(String id) async {
    final box = await Hive.openBox<Course>(_courseBoxName);
    return box.get(id);
  }

  // Initialize with sample data
  static Future<void> initializeSampleData() async {
    final courseBox = await Hive.openBox<Course>(_courseBoxName);
    
    // Only add sample data if box is empty
    if (courseBox.isEmpty) {
      final sampleCourses = [
        Course(
          id: '1',
          title: 'Flutter Development',
          description: 'Learn Flutter from scratch and build beautiful mobile apps. Master Dart programming and create cross-platform applications.',
          instructor: 'John Doe',
          rating: 4.8,
          students: 12500,
          duration: '12 hours',
          category: 'Mobile Development',
          imageUrl: '🎓',
        ),
        Course(
          id: '2',
          title: 'Web Development',
          description: 'Complete web development course covering HTML, CSS, JavaScript, and modern frameworks like React and Vue.',
          instructor: 'Jane Smith',
          rating: 4.7,
          students: 18900,
          duration: '20 hours',
          category: 'Web Development',
          imageUrl: '💻',
        ),
        Course(
          id: '3',
          title: 'Data Science',
          description: 'Master data science with Python, machine learning, and data visualization. Build real-world projects.',
          instructor: 'Mike Johnson',
          rating: 4.9,
          students: 15200,
          duration: '30 hours',
          category: 'Data Science',
          imageUrl: '📊',
        ),
        Course(
          id: '4',
          title: 'UI/UX Design',
          description: 'Learn the principles of user interface and user experience design. Create stunning and intuitive designs.',
          instructor: 'Sarah Williams',
          rating: 4.6,
          students: 9800,
          duration: '15 hours',
          category: 'Design',
          imageUrl: '🎨',
        ),
        Course(
          id: '5',
          title: 'Python Programming',
          description: 'From beginner to advanced Python programming. Learn data structures, algorithms, and build projects.',
          instructor: 'David Brown',
          rating: 4.8,
          students: 22100,
          duration: '25 hours',
          category: 'Programming',
          imageUrl: '🐍',
        ),
        Course(
          id: '6',
          title: 'Cloud Computing',
          description: 'Understand cloud platforms like AWS, Azure, and Google Cloud. Deploy and manage cloud infrastructure.',
          instructor: 'Emily Davis',
          rating: 4.7,
          students: 11200,
          duration: '18 hours',
          category: 'Cloud',
          imageUrl: '☁️',
        ),
      ];

      for (var course in sampleCourses) {
        await courseBox.put(course.id, course);
      }
    }

    // Initialize default users if not exists
    final userBox = await Hive.openBox<User>(_userBoxName);
    if (userBox.isEmpty) {
      // Default teacher
      await userBox.put('teacher', User(
        username: 'teacher',
        password: 'teacher123',
        email: 'teacher@lms.com',
        name: 'Teacher User',
        role: 'teacher',
      ));
      // Default student
      await userBox.put('student', User(
        username: 'student',
        password: 'student123',
        email: 'student@lms.com',
        name: 'Student User',
        role: 'student',
      ));
    }
  }

  // Assignment operations
  static Future<void> addAssignment(Assignment assignment) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    await box.put(assignment.id, assignment);
  }

  static Future<List<Assignment>> getAssignmentsByStudent(String username) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    return box.values.where((a) => a.studentUsername == username).toList();
  }

  static Future<List<Assignment>> getAssignmentsByCourse(String courseId) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    return box.values.where((a) => a.courseId == courseId).toList();
  }

  static Future<List<Assignment>> getAssignmentsByTeacher(String teacherUsername) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    return box.values.where((a) => a.teacherUsername == teacherUsername).toList();
  }

  static Future<List<Assignment>> getAvailableAssignments(String courseId) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    return box.values
        .where((a) => a.courseId == courseId && a.studentUsername == null)
        .toList();
  }

  static Future<Assignment?> getAssignment(String id) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    return box.get(id);
  }

  static Future<void> updateAssignment(Assignment assignment) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    await box.put(assignment.id, assignment);
  }

  static Future<void> deleteAssignment(String id) async {
    final box = await Hive.openBox<Assignment>(_assignmentBoxName);
    await box.delete(id);
  }

  // Quiz operations
  static Future<void> addQuiz(Quiz quiz) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    await box.put(quiz.id, quiz);
  }

  static Future<List<Quiz>> getQuizzesByStudent(String username) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    return box.values.where((q) => q.studentUsername == username).toList();
  }

  static Future<List<Quiz>> getQuizzesByCourse(String courseId) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    return box.values.where((q) => q.courseId == courseId).toList();
  }

  static Future<List<Quiz>> getAvailableQuizzes(String courseId) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    return box.values
        .where((q) => q.courseId == courseId && q.studentUsername == null)
        .toList();
  }

  static Future<Quiz?> getQuiz(String id) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    return box.get(id);
  }

  static Future<void> updateQuiz(Quiz quiz) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    await box.put(quiz.id, quiz);
  }

  static Future<void> deleteQuiz(String id) async {
    final box = await Hive.openBox<Quiz>(_quizBoxName);
    await box.delete(id);
  }

  // Presentation operations
  static Future<void> addPresentation(Presentation presentation) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    await box.put(presentation.id, presentation);
  }

  static Future<List<Presentation>> getPresentationsByStudent(String username) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    return box.values.where((p) => p.studentUsername == username).toList();
  }

  static Future<List<Presentation>> getPresentationsByCourse(String courseId) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    return box.values.where((p) => p.courseId == courseId).toList();
  }

  static Future<Presentation?> getPresentation(String id) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    return box.get(id);
  }

  static Future<void> updatePresentation(Presentation presentation) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    await box.put(presentation.id, presentation);
  }

  static Future<void> deletePresentation(String id) async {
    final box = await Hive.openBox<Presentation>(_presentationBoxName);
    await box.delete(id);
  }
}

