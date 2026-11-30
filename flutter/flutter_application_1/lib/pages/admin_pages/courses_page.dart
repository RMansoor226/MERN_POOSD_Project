import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/services/course_service.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/pages/course_catalog_page.dart';
import 'package:flutter_application_1/services/department_service.dart';

import 'package:flutter_application_1/pages/class_search_page.dart';
import 'package:flutter_application_1/pages/programs_page.dart';

import '../../services/auth_service.dart';
import '../../services/admin_service.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({
    super.key,
    required this.userId,
    required this.role,
    required this.method,
    this.course,
  });

  final String userId;
  final String role;
  final String method;
  final dynamic course;

  @override
  State<CoursesPage> createState() => _CoursesPage();
}

class _CoursesPage extends State<CoursesPage> {
  final authService = AuthService();
  final adminService = AdminService();
  final departmentService = DepartmentService();
  final courseService = CourseService();

  final subjectController = TextEditingController();
  final numberController = TextEditingController();
  final titleController = TextEditingController();
  final creditsController = TextEditingController();
  final descriptionController = TextEditingController();
  final attributesController = TextEditingController();
  final otherRequirementsController = TextEditingController();

  String? selectedDepartmentId;
  String? selectedCorequisiteId;

  List<dynamic> selectedCorequisites = [];
  
  List<dynamic> departments = [];
  List<dynamic> courses = [];

  final List<Map<String, dynamic>> prerequisiteGroups = [
    {
      'condition': 'and',
      'rows': <Map<String, dynamic>>[],
    },
  ];

  @override initState() {
    super.initState();
    getDepartments();
    getCourses();
    debugPrint(widget.course.toString());
    if (widget.course != null) {
      subjectController.text = widget.course['subject']?.toString() ?? '';
      numberController.text = widget.course['number']?.toString() ?? '';
      titleController.text = widget.course['title']?.toString() ?? '';
      creditsController.text = widget.course['credits']?.toString() ?? '0';
      descriptionController.text = widget.course['description']?.toString() ?? '';

      selectedDepartmentId = widget.course['departmentId']['_id']?.toString();
      attributesController.text = widget.course['attributes'].join(', ') ?? '';
      otherRequirementsController.text = widget.course['prereqText']?.toString() ?? '';

      for (int i = 0; i < widget.course['coreqs'].length; i++) {
        selectedCorequisites.add(widget.course['coreqs'][i]);
      }
    }
  }

  @override
  void dispose() {
    subjectController.dispose();
    numberController.dispose();
    titleController.dispose();
    creditsController.dispose();
    descriptionController.dispose();
    attributesController.dispose();
    otherRequirementsController.dispose();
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

        debugPrint(departments.toString());

      } else {
        debugPrint('Request failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Could not load user: $e');
    }
  }

  Future<void> getCourses() async {
    try {
      final response = await courseService.getAllCourses();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);

        setState(() {
          courses = data['items'];
        });

      } else {
        debugPrint('Request failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Could not load user: $e');
    }
  }

  Widget buildPrerequisitesWidget() {
    final theme = Theme.of(context);
    const grades = ['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D', 'F'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(prerequisiteGroups.length, (groupIndex) {
          final group = prerequisiteGroups[groupIndex];
          final rows = group['rows'] as List<Map<String, dynamic>>;

          return Card(
            color: theme.colorScheme.secondaryContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: group['condition'] as String,
                          decoration:
                              const InputDecoration(labelText: 'Match courses'),
                          items: const [
                            DropdownMenuItem(
                              value: 'and',
                              child: Text('AND', style: TextStyle(color: Colors.white)),
                            ),
                            DropdownMenuItem(
                              value: 'or',
                              child: Text('OR', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => group['condition'] = value);
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove prerequisite section',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: prerequisiteGroups.length == 1
                            ? null
                            : () {
                                setState(() {
                                  prerequisiteGroups.removeAt(groupIndex);
                                });
                              },
                      ),
                    ],
                  ),

                  ...List.generate(rows.length, (rowIndex) {
                    final row = rows[rowIndex];

                    return Card(
                      color: theme.colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: row['courseId'] as String?,
                              decoration:
                                  const InputDecoration(labelText: 'Course'),
                              items: courses
                                  .map<DropdownMenuItem<String>>((course) {
                                return DropdownMenuItem<String>(
                                  value: course['_id'].toString(),
                                  child: Text(
                                    '${course['subject']} ${course['number']} — ${course['title']}',
                                    style: TextStyle(color: Colors.white),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => row['courseId'] = value);
                              },
                            ),
                            DropdownButtonFormField<String>(
                              initialValue: row['minGrade'] as String?,
                              decoration: const InputDecoration(
                                labelText: 'Minimum grade',
                              ),
                              style: TextStyle(color: Colors.white),
                              items: grades.map((grade) {
                                return DropdownMenuItem<String>(
                                  value: grade,
                                  child: Text(grade),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => row['minGrade'] = value);
                              },
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Concurrent enrollment allowed',
                                style: TextStyle(color: Colors.white),
                              ),
                              value: row['concurrentOk'] as bool,
                              onChanged: (value) {
                                setState(() {
                                  row['concurrentOk'] = value ?? false;
                                });
                              },
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                tooltip: 'Remove course',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  setState(() => rows.removeAt(rowIndex));
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        rows.add({
                          'courseId': null,
                          'minGrade': null,
                          'concurrentOk': false,
                        });
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add course'),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Inside your build method:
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
        title: Text('Edit Course', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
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
                  controller: subjectController,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.characters,
                ),
                TextFormField(
                  controller: numberController,
                  decoration: const InputDecoration(labelText: 'Number'),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  style: const TextStyle(color: Colors.white),
                  textCapitalization: TextCapitalization.words,
                ),
                TextFormField(
                  controller: creditsController,
                  decoration: const InputDecoration(labelText: 'Credits'),
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: selectedDepartmentId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  style: const TextStyle(color: Colors.white),
                  items: departments.map<DropdownMenuItem<String>>((department) {
                    return DropdownMenuItem<String>(
                      value: department['_id'].toString(),
                      child: Text(department['name'].toString()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => selectedDepartmentId = value);
                  },
                ),

                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                ),
                TextFormField(
                  controller: attributesController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Attributes',
                    hintText: 'Enter attributes',
                  ),
                ),

                const SizedBox(height: 16),

                buildPrerequisitesWidget(),

                TextFormField(
                  controller: otherRequirementsController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Other requirements'),
                  maxLines: 3,
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  key: ValueKey(selectedCorequisites.length), // Rebuild/reset after each selection
                  initialValue: null,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Add corequisite'),
                  style: const TextStyle(color: Colors.white),
                  items: courses
                      .where((course) =>
                          !selectedCorequisites.contains(course['_id'].toString()))
                      .map<DropdownMenuItem<String>>((course) {
                    return DropdownMenuItem<String>(
                      value: course['_id'].toString(),
                      child: Text(
                        '${course['subject']} ${course['number']} — ${course['title']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      if (!selectedCorequisites.contains(value)) {
                        selectedCorequisites.add(value);
                      }
                    });
                  },
                ),
                ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: selectedCorequisites.length,
                itemBuilder: (context, index) {
                  final id = selectedCorequisites[index];

                  final course = courses.firstWhere(
                    (course) => course['_id'].toString() == id,
                  );

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${course['subject']} ${course['number']} — ${course['title']}',
                      style: const TextStyle(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Remove corequisite',
                      onPressed: () {
                        setState(() {
                          selectedCorequisites.removeAt(index);
                        });
                      },
                    ),
                  );
                },
              ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed:() async {
                        final group = prerequisiteGroups.first;
                        final rows = group['rows'] as List<Map<String, dynamic>>;

                        final items = rows.where((row) => row['courseId'] != null)
                          .map((row) => {
                                'courseId': row['courseId'],
                                if (row['minGrade'] != null) 'minGrade': row['minGrade'],
                                if (row['concurrentOk'] == true) 'concurrentOk': true,
                              })
                          .toList();

                        final Map<String, dynamic>? data = items.isEmpty
                            ? null
                            : {
                                'op': (group['condition'] as String).toUpperCase(),
                                'items': items,
                              };

                        debugPrint(selectedDepartmentId);
                        
                        try {
                          dynamic response;

                          if (widget.method == 'patch') {
                            response = await adminService.patchCourses(
                              id: widget.course['_id'],
                              subject: subjectController.text,
                              number: numberController.text,
                              title: titleController.text,
                              credits: int.parse(creditsController.text),
                              description: descriptionController.text,
                              departmentId: selectedDepartmentId,
                              attributes: attributesController.text
                                .split(',').map((value) => value.trim())
                                .where((value) => value.isNotEmpty).toList(),
                              prereqs: data,
                              coreqs: selectedCorequisites,
                              prereqText: otherRequirementsController.text
                            );
                          } else {
                            response = await adminService.postCourses(
                              subject: subjectController.text,
                              number: numberController.text,
                              title: titleController.text,
                              credits: int.parse(creditsController.text),
                              description: descriptionController.text,
                              departmentId: selectedDepartmentId,
                              attributes: attributesController.text
                                .split(',').map((value) => value.trim())
                                .where((value) => value.isNotEmpty).toList(),
                              prereqs: data,
                              coreqs: selectedCorequisites,
                              prereqText: otherRequirementsController.text
                            );
                          }

                          if (!context.mounted) return;

                          final departmentIdx = departments.indexWhere(
                            (d) =>  d['_id'] == selectedDepartmentId,
                          );
                          
                          if (response.statusCode >= 200 && response.statusCode < 300) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(widget.method == 'patch' ? 'Term updated' : 'Term created')),
                            );
                            final formData = {
                              'response': jsonDecode(response.body),
                              'department': departments[departmentIdx]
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
                        widget.method != 'patch' ? 'Create Course' : 'Save Changes',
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
        )
      )
    );
  }
}