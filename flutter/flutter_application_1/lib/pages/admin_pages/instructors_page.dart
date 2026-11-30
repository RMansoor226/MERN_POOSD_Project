import 'dart:convert';

import 'package:flutter_application_1/pages/course_catalog_page.dart';
import 'package:flutter_application_1/services/department_service.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/pages/class_search_page.dart';
import 'package:flutter_application_1/pages/programs_page.dart';

import '../../services/auth_service.dart';
import '../../services/admin_service.dart';

class InstructorsPage extends StatefulWidget {
  const InstructorsPage({
    super.key,
    required this.userId,
    required this.role,
    required this.method,
    this.instructor,
  });

  final String userId;
  final String role;
  final String method;
  final dynamic instructor;

  @override
  State<InstructorsPage> createState() => _InstructorsPage();
}

class _InstructorsPage extends State<InstructorsPage> {
  final authService = AuthService();
  final adminService = AdminService();
  final departmentService = DepartmentService();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final titleController = TextEditingController();
  final emailController = TextEditingController();

  List<dynamic> departments = [];
  List<dynamic> instructorAccounts = [];

  String? selectedDepartmentId;
  String? selectedInstructorAccountId;

  @override
  void initState() {
    super.initState();
    getDepartments();
    if (departments.isNotEmpty) {
      selectedDepartmentId ??= departments.first['_id'].toString();
    }
    getInstructorAccounts();
    if (instructorAccounts.isNotEmpty) {
      selectedInstructorAccountId ??= instructorAccounts.first['_id'].toString();
    }
    if (widget.instructor != null) {
      firstNameController.text = widget.instructor['firstName']?.toString() ?? '';
      lastNameController.text = widget.instructor['lastName']?.toString() ?? '';
      titleController.text = widget.instructor['title']?.toString() ?? '';
      emailController.text = widget.instructor['email']?.toString() ?? '';

      selectedDepartmentId = widget.instructor['departmentId']?.toString();
      selectedInstructorAccountId = widget.instructor['userId'];
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    titleController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> getDepartments() async {
    try {
      final response = await departmentService.getAllDepartments();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);

        setState(() {
          departments = data['items'];
        });

      } else {
        debugPrint('Request failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Could not load user: $e');
    }
  }

  Future<void> getInstructorAccounts() async {
    try {
      final response = await adminService.getUsers();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        
        setState(() {
          instructorAccounts = data.where((u) {
            return true;
          }).toList();
        });
      } else {
        debugPrint('Request failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Could not load user: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(
          color: theme.colorScheme.primary,
          width:  2,
          )
        ),
        title: Text('Edit Instructor', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
        leading: Builder(
          builder: (context) => Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            shape: BoxShape.circle,
            ),
            child: IconButton(onPressed: () => Scaffold.of(context).openDrawer(),
            icon: Icon(Icons.menu, color: theme.colorScheme.secondary))
          )
        )
      ),
      drawer: Drawer(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: 100,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(16),
              child: Text('Navigation', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ),
            ListTile(
              title: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Admin', style: TextStyle(color: Colors.white)),
              ),
              onTap: () {
                Navigator.pop(context);
              }
            ),
            ListTile(
              title: Text('Course Catalog', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => CourseCatalogPage(userId: widget.userId, role: 'admin')));
              }
            ),
            ListTile(
              title: Text('Class Search', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => ClassSearchPage(userId: widget.userId, role: widget.role)));
              }
            ),
            ListTile(
              title: Text('Programs', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => ProgramsPage(userId: widget.userId, role: widget.role)));
              }
            ),
            ListTile(
              title: const Text('Logout', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                await authService.logout();
                
                if (!context.mounted) return;

                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
            )
          ]
        )
      ),
      backgroundColor: theme.colorScheme.surface,
      body: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: 360,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 4,
                ),
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: firstNameController,
                  decoration: const InputDecoration(labelText: 'First name'),
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: lastNameController,
                  decoration: const InputDecoration(labelText: 'Last name'),
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  style: const TextStyle(color: Colors.white),
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedDepartmentId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  style: const TextStyle(color: Colors.white),
                  items: departments.map((department) {
                    return DropdownMenuItem<String>(
                      value: department['_id'].toString(),
                      child: Text('${department['name'].toString()} (${department['code'].toString()})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedDepartmentId = value);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedInstructorAccountId,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Instructor account',
                  ),
                  items: instructorAccounts.map((account) {
                    return DropdownMenuItem<String>(
                      value: account['_id'].toString(),
                      child: Text('${account['firstName']} ${account['lastName']} (${account['login']}, ${account['email']})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedInstructorAccountId = value);
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed:() async {
                            if (selectedDepartmentId == null ||
                            selectedInstructorAccountId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a department and instructor account.'),
                            ),
                          );
                          return;
                        }

                        try {
                          dynamic response;

                          if (widget.method == 'patch') {
                            response = await adminService.patchInstructor(
                              id: widget.instructor['_id'],
                              firstName: firstNameController.text,
                              lastName: lastNameController.text,
                              email: emailController.text,
                              title: titleController.text,
                              departmentId: selectedDepartmentId,
                              userId: selectedInstructorAccountId,
                            );
                          } else {
                            response = await adminService.postInstructor(
                              firstName: firstNameController.text,
                              lastName: lastNameController.text,
                              email: emailController.text,
                              title: titleController.text,
                              departmentId: selectedDepartmentId,
                              userId: selectedInstructorAccountId,
                            );
                          }

                          if (!context.mounted) return;
                          
                          if (response.statusCode >= 200 && response.statusCode < 300) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(widget.method == 'patch' ? 'Term updated' : 'Term created')),
                            );
                            final formData = {
                              'response': jsonDecode(response.body),
                            };

                            Navigator.pop(context, formData);
                          }
                          else {
                            final error = jsonDecode(response.body);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${error['error']}: ${error['details']}')),
                            );
                          }

                        } catch (e) {
                          debugPrint('Could not load user: $e');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                      ),
                      child: Text(
                        widget.method != 'patch' ? 'Create Instructor' : 'Save changes',
                        style: TextStyle(color: theme.colorScheme.secondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
