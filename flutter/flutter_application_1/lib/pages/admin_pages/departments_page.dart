import 'dart:convert';

import 'package:flutter_application_1/pages/admin_page.dart';
import 'package:flutter_application_1/pages/course_catalog_page.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/pages/class_search_page.dart';
import 'package:flutter_application_1/pages/programs_page.dart';
import 'package:flutter_application_1/pages/course_display_page.dart';

import '../../services/auth_service.dart';
import '../../services/admin_service.dart';

class DepartmentsPage extends StatefulWidget {
  const DepartmentsPage({super.key, required this.userId, this.department, required this.role, required this.method});

  final String userId;
  final String role;
  final String method;
  final dynamic department;

  @override
  State<DepartmentsPage> createState() => _DepartmentsPage();
}

class _DepartmentsPage extends State<DepartmentsPage> {
  final authService = AuthService();
  final adminService = AdminService();

  final codeController = TextEditingController();
  final nameController = TextEditingController();

  void loadInfo() {
    codeController.text = widget.department['code'];
    nameController.text = widget.department['name'];
  }

  @override
  void initState() {
    super.initState();
    if (widget.department != null) {
      loadInfo();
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
        title: Text('Edit Department', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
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
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 360,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.primary,
                        width: 4
                      )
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: codeController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Code'),
                        keyboardType: TextInputType.text,
                      ),
                      TextFormField(
                        controller: nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Name'),
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              try {
                                dynamic response;
                                if (response != 'patch') {
                                  response = await adminService.postDepartment(codeController.text, nameController.text);
                                }
                                else {
                                  response = await adminService.patchDepartment(widget.department['_id'], codeController.text, nameController.text);
                                }
                                if (!context.mounted) return;

                                if (response.statusCode >= 200 && response.statusCode < 300) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(widget.method != 'patch' ? 'Department Created' : 'Department Updated')),
                                  );
                                  Navigator.pop(context, {'code': codeController.text.toUpperCase(), 'name': nameController.text, 'response': jsonDecode(response.body)});
                                } else {
                                  debugPrint('Request failed: ${response.statusCode} ${response.body}');
                                }
                              } catch (e) {
                                debugPrint('Could not load user: $e ${widget.department['_id']}');
                              }
                            },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary
                          ),
                            child: Text(widget.method != 'patch' ? 'Create department' : 'Save changes', style: TextStyle(color: theme.colorScheme.secondary),),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ],
                  )
                ),
              ),
            ]
          )
        )
      )
    );
  }
}