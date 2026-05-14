import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../services/database_service.dart';
import 'add_presentation_page.dart';
import 'submissions_page.dart';
import 'student_assignments_page.dart';
import 'student_quizzes_page.dart';
import 'student_login_page.dart';

class StudentDashboard extends StatefulWidget {
  final Course? selectedCourse;

  const StudentDashboard({super.key, this.selectedCourse});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  User? _currentUser;
  Course? _selectedCourse;
  List<Course> _courses = [];

  @override
  void initState() {
    super.initState();
    _selectedCourse = widget.selectedCourse;
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await DatabaseService.getCurrentUser();
    final courses = await DatabaseService.getAllCourses();
    setState(() {
      _currentUser = user;
      _courses = courses;
      if (_selectedCourse == null && _courses.isNotEmpty) {
        _selectedCourse = _courses.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade600,
                            Colors.purple.shade600,
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.dashboard,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Student Dashboard',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            _currentUser?.name ?? 'Student',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.assignment),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SubmissionsPage(),
                          ),
                        );
                      },
                      tooltip: 'View Submissions',
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () async {
                        await DatabaseService.logout();
                        if (mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const StudentLoginPage(),
                            ),
                          );
                        }
                      },
                      tooltip: 'Logout',
                    ),
                  ],
                ),
              ),
              // Course Selector
              if (_courses.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: DropdownButtonFormField<Course>(
                    value: _selectedCourse,
                    decoration: InputDecoration(
                      labelText: 'Select Course',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _courses.map((course) {
                      return DropdownMenuItem<Course>(
                        value: course,
                        child: Text(course.title),
                      );
                    }).toList(),
                    onChanged: (course) {
                      setState(() => _selectedCourse = course);
                    },
                  ),
                ),
              // Action Cards
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildActionCard(
                        icon: Icons.assignment,
                        title: 'Assignments',
                        color: Colors.blue,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentAssignmentsPage(
                                  course: _selectedCourse!,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.quiz,
                        title: 'Take Quiz',
                        color: Colors.green,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentQuizzesPage(
                                  course: _selectedCourse!,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.slideshow,
                        title: 'Upload Presentation',
                        color: Colors.orange,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddPresentationPage(
                                  course: _selectedCourse!,
                                ),
                              ),
                            ).then((_) => setState(() {}));
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.folder,
                        title: 'My Submissions',
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubmissionsPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: color,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

