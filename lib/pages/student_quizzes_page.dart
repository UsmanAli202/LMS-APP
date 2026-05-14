import 'package:flutter/material.dart';
import '../models/quiz.dart';
import '../models/course.dart';
import '../services/database_service.dart';
import 'attempt_quiz_page.dart';

class StudentQuizzesPage extends StatefulWidget {
  final Course course;

  const StudentQuizzesPage({super.key, required this.course});

  @override
  State<StudentQuizzesPage> createState() => _StudentQuizzesPageState();
}

class _StudentQuizzesPageState extends State<StudentQuizzesPage> {
  List<Quiz> _availableQuizzes = [];
  List<Quiz> _myQuizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final user = await DatabaseService.getCurrentUser();
      final available = await DatabaseService.getAvailableQuizzes(widget.course.id);
      final myQuizzes = await DatabaseService.getQuizzesByStudent(user!.username);
      final myCourseQuizzes = myQuizzes.where((q) => q.courseId == widget.course.id).toList();
      
      setState(() {
        _availableQuizzes = available;
        _myQuizzes = myCourseQuizzes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quizzes - ${widget.course.title}'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Available', icon: Icon(Icons.quiz)),
                      Tab(text: 'My Attempts', icon: Icon(Icons.history)),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildAvailableQuizzes(),
                        _buildMyQuizzes(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAvailableQuizzes() {
    if (_availableQuizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'No quizzes available',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _availableQuizzes.length,
      itemBuilder: (context, index) {
        final quiz = _availableQuizzes[index];
        return _buildQuizCard(quiz, isAvailable: true);
      },
    );
  }

  Widget _buildMyQuizzes() {
    if (_myQuizzes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'No quiz attempts yet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myQuizzes.length,
      itemBuilder: (context, index) {
        final quiz = _myQuizzes[index];
        return _buildQuizCard(quiz, isAvailable: false);
      },
    );
  }

  Widget _buildQuizCard(Quiz quiz, {required bool isAvailable}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.quiz, color: Colors.green),
        ),
        title: Text(
          quiz.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(quiz.description),
            const SizedBox(height: 4),
            Text('Questions: ${quiz.questions.length}'),
            if (quiz.score != null)
              Text(
                'Score: ${quiz.score}/${quiz.totalQuestions}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
          ],
        ),
        trailing: isAvailable
            ? ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AttemptQuizPage(
                        quiz: quiz,
                        course: widget.course,
                      ),
                    ),
                  ).then((_) => _loadData());
                },
                child: const Text('Attempt'),
              )
            : Icon(
                Icons.check_circle,
                color: quiz.completedAt != null ? Colors.green : Colors.grey,
              ),
        onTap: isAvailable
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AttemptQuizPage(
                      quiz: quiz,
                      course: widget.course,
                    ),
                  ),
                ).then((_) => _loadData());
              }
            : null,
      ),
    );
  }
}

