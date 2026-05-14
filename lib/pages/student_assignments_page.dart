import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/assignment.dart';
import '../models/course.dart';
import '../services/database_service.dart';
import 'submit_assignment_page.dart';

class StudentAssignmentsPage extends StatefulWidget {
  final Course course;

  const StudentAssignmentsPage({super.key, required this.course});

  @override
  State<StudentAssignmentsPage> createState() => _StudentAssignmentsPageState();
}

class _StudentAssignmentsPageState extends State<StudentAssignmentsPage> {
  List<Assignment> _availableAssignments = [];
  List<Assignment> _myAssignments = [];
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
      final available = await DatabaseService.getAvailableAssignments(widget.course.id);
      final myAssignments = await DatabaseService.getAssignmentsByStudent(user!.username);
      final myCourseAssignments = myAssignments.where((a) => a.courseId == widget.course.id).toList();
      
      setState(() {
        _availableAssignments = available;
        _myAssignments = myCourseAssignments;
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
        title: Text('Assignments - ${widget.course.title}'),
        backgroundColor: Colors.blue.shade600,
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
                      Tab(text: 'Available', icon: Icon(Icons.assignment)),
                      Tab(text: 'My Submissions', icon: Icon(Icons.folder)),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildAvailableAssignments(),
                        _buildMyAssignments(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAvailableAssignments() {
    if (_availableAssignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'No assignments available',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _availableAssignments.length,
      itemBuilder: (context, index) {
        final assignment = _availableAssignments[index];
        return _buildAssignmentCard(assignment, isAvailable: true);
      },
    );
  }

  Widget _buildMyAssignments() {
    if (_myAssignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'No submissions yet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myAssignments.length,
      itemBuilder: (context, index) {
        final assignment = _myAssignments[index];
        return _buildAssignmentCard(assignment, isAvailable: false);
      },
    );
  }

  Widget _buildAssignmentCard(Assignment assignment, {required bool isAvailable}) {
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
      child: ListTile(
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
            Text(assignment.description),
            const SizedBox(height: 4),
            Text('Due: ${DateFormat('MMM dd, yyyy').format(assignment.dueDate)}'),
            if (assignment.status != 'pending')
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
        trailing: isAvailable
            ? ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubmitAssignmentPage(
                        assignment: assignment,
                        course: widget.course,
                      ),
                    ),
                  ).then((_) => _loadData());
                },
                child: const Text('Submit'),
              )
            : Icon(Icons.check_circle, color: statusColor),
        onTap: isAvailable
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubmitAssignmentPage(
                      assignment: assignment,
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

