import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/assignment.dart';
import '../models/quiz.dart';
import '../models/presentation.dart';
import '../services/database_service.dart';

class SubmissionsPage extends StatefulWidget {
  final bool isTeacher;

  const SubmissionsPage({super.key, this.isTeacher = false});

  @override
  State<SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends State<SubmissionsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Assignment> _assignments = [];
  List<Quiz> _quizzes = [];
  List<Presentation> _presentations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final user = await DatabaseService.getCurrentUser();
      if (user != null) {
        if (widget.isTeacher && user.role == 'teacher') {
          // Teacher view - see all submissions
          final assignments = await DatabaseService.getAssignmentsByTeacher(
            user.username,
          );
          // For now, show teacher's created assignments
          setState(() {
            _assignments = assignments;
            _quizzes = [];
            _presentations = [];
            _isLoading = false;
          });
        } else {
          // Student view - see own submissions
          final assignments = await DatabaseService.getAssignmentsByStudent(
            user.username,
          );
          final quizzes = await DatabaseService.getQuizzesByStudent(
            user.username,
          );
          final presentations = await DatabaseService.getPresentationsByStudent(
            user.username,
          );
          setState(() {
            _assignments = assignments;
            _quizzes = quizzes;
            _presentations = presentations;
            _isLoading = false;
          });
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading submissions: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Submissions'),
        backgroundColor: Colors.purple.shade600,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Assignments', icon: Icon(Icons.assignment)),
            Tab(text: 'Quizzes', icon: Icon(Icons.quiz)),
            Tab(text: 'Presentations', icon: Icon(Icons.slideshow)),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade50,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildAssignmentsTab(),
                  _buildQuizzesTab(),
                  _buildPresentationsTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildAssignmentsTab() {
    if (_assignments.isEmpty) {
      return _buildEmptyState('No assignments submitted yet', Icons.assignment);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _assignments.length,
      itemBuilder: (context, index) {
        final assignment = _assignments[index];
        return _buildAssignmentCard(assignment);
      },
    );
  }

  Widget _buildQuizzesTab() {
    if (_quizzes.isEmpty) {
      return _buildEmptyState('No quizzes created yet', Icons.quiz);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _quizzes.length,
      itemBuilder: (context, index) {
        final quiz = _quizzes[index];
        return _buildQuizCard(quiz);
      },
    );
  }

  Widget _buildPresentationsTab() {
    if (_presentations.isEmpty) {
      return _buildEmptyState(
        'No presentations uploaded yet',
        Icons.slideshow,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _presentations.length,
      itemBuilder: (context, index) {
        final presentation = _presentations[index];
        return _buildPresentationCard(presentation);
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentCard(Assignment assignment) {
    final isOverdue = assignment.dueDate.isBefore(DateTime.now()) &&
        assignment.status != 'submitted';
    final statusColor = assignment.status == 'submitted'
        ? Colors.green
        : isOverdue
            ? Colors.red
            : Colors.orange;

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
      child: ExpansionTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.assignment, color: statusColor),
        ),
        title: Text(
          assignment.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Due: ${DateFormat('MMM dd, yyyy').format(assignment.dueDate)}'),
            const SizedBox(height: 4),
            Chip(
              label: Text(assignment.status.toUpperCase()),
              backgroundColor: statusColor.withOpacity(0.1),
              labelStyle: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Description:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(assignment.description),
                if (assignment.filePath != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.attach_file, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          assignment.filePath!.split('/').last,
                          style: TextStyle(color: Colors.blue.shade600),
                        ),
                      ),
                    ],
                  ),
                ],
                if (assignment.grade != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.grade, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'Grade: ${assignment.grade}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (assignment.feedback != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Feedback: ${assignment.feedback}',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizCard(Quiz quiz) {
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
            Text('Created: ${DateFormat('MMM dd, yyyy').format(quiz.createdAt)}'),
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
        trailing: quiz.completedAt != null
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
        onTap: () {
          _showQuizDetails(quiz);
        },
      ),
    );
  }

  Widget _buildPresentationCard(Presentation presentation) {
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
            color: Colors.orange.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.slideshow, color: Colors.orange),
        ),
        title: Text(
          presentation.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Uploaded: ${DateFormat('MMM dd, yyyy').format(presentation.uploadedDate)}',
            ),
            if (presentation.filePath != null)
              Text(
                presentation.filePath!.split('/').last,
                style: TextStyle(
                  color: Colors.blue.shade600,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          _showPresentationDetails(presentation);
        },
      ),
    );
  }

  void _showQuizDetails(Quiz quiz) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(quiz.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Description: ${quiz.description}'),
              const SizedBox(height: 16),
              Text('Total Questions: ${quiz.questions.length}'),
              if (quiz.score != null)
                Text('Score: ${quiz.score}/${quiz.totalQuestions}'),
              const SizedBox(height: 16),
              const Text(
                'Questions:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...quiz.questions.asMap().entries.map((entry) {
                final index = entry.key;
                final question = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Q${index + 1}: ${question.question}'),
                      ...question.options.asMap().entries.map((opt) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 16, top: 4),
                          child: Row(
                            children: [
                              Text('${String.fromCharCode(65 + opt.key)}. '),
                              Text(opt.value),
                              if (opt.key == question.correctAnswerIndex)
                                const Icon(Icons.check, color: Colors.green, size: 16),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPresentationDetails(Presentation presentation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(presentation.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Description: ${presentation.description}'),
              const SizedBox(height: 12),
              Text(
                'Uploaded: ${DateFormat('MMM dd, yyyy - hh:mm a').format(presentation.uploadedDate)}',
              ),
              if (presentation.filePath != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.attach_file, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(presentation.filePath!.split('/').last),
                    ),
                  ],
                ),
              ],
              if (presentation.notes != null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(presentation.notes!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

