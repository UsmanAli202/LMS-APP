import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../services/database_service.dart';
import 'add_assignment_page.dart';
import 'add_quiz_page.dart';
import 'add_presentation_page.dart';
import 'teacher_login_page.dart';
import 'courses_page.dart';
import 'submissions_page.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  User? _currentUser;
  Course? _selectedCourse;
  List<Course> _courses = [];

  @override
  void initState() {
    super.initState();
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

  Future<void> _handleLogout() async {
    await DatabaseService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TeacherLoginPage()),
      );
    }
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
              Colors.orange.shade50,
              Colors.red.shade50,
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
                            Colors.orange.shade600,
                            Colors.red.shade600,
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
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
                            'Teacher Dashboard',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Welcome, ${_currentUser?.name ?? 'Teacher'}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.school),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (BuildContext context) => const CoursesPage(),
                          ),
                        );
                      },
                      tooltip: 'View Courses',
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: _handleLogout,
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
                        title: 'Create Assignment',
                        color: Colors.blue,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) => AddAssignmentPage(
                                  course: _selectedCourse!,
                                  isTeacher: true,
                                ),
                              ),
                            ).then((value) => setState(() {}));
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.quiz,
                        title: 'Create Quiz',
                        color: Colors.green,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) => AddQuizPage(
                                  course: _selectedCourse!,
                                  isTeacher: true,
                                ),
                              ),
                            ).then((value) => setState(() {}));
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.slideshow,
                        title: 'Upload Material',
                        color: Colors.orange,
                        onTap: () {
                          if (_selectedCourse != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) => AddPresentationPage(
                                  course: _selectedCourse!,
                                  isTeacher: true,
                                ),
                              ),
                            ).then((value) => setState(() {}));
                          }
                        },
                      ),
                      _buildActionCard(
                        icon: Icons.view_list,
                        title: 'View Submissions',
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (BuildContext context) => const SubmissionsPage(isTeacher: true),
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

