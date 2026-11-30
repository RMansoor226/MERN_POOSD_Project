import 'dart:convert';

import 'package:flutter_application_1/pages/admin_pages/courses_page.dart';
import 'package:flutter_application_1/pages/admin_pages/departments_page.dart';
import 'package:flutter_application_1/pages/admin_pages/instructors_page.dart';
import 'package:flutter_application_1/pages/admin_pages/terms_page.dart';
import 'package:flutter_application_1/services/admin_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/pages/course_catalog_page.dart';
import 'package:flutter_application_1/pages/class_search_page.dart';
import 'package:flutter_application_1/pages/programs_page.dart';
import 'package:flutter_application_1/pages/admin_page.dart';

import '../services/auth_service.dart';


class AdminPageDisplay extends StatefulWidget {
  const AdminPageDisplay({super.key, required this.userId, required this.pageType, required this.role, this.title, required this.information});

  final String userId;
  final String pageType;
  final String role;
  final String? title;
  final List<dynamic> information;

  @override
  State<AdminPageDisplay> createState() => _AdminPageDisplayState();
}

class _AdminPageDisplayState extends State<AdminPageDisplay> {
  final authService = AuthService();
  final adminService = AdminService();

  List<dynamic> curInfo = [];

  // search function stuff
  final searchController = TextEditingController();
  List<dynamic> filteredInfo = [];
  String query = '';

  // instructor search


  void getFilteredInfo() {
    final q = query.toLowerCase();

    final type = widget.pageType;
    if (type == 'departments') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          if (i['code'].toLowerCase().contains(q) || i['name'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
    else if (type == 'terms') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          if (i['name'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
    else if (type == 'instructors') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          final name = '${i['firstName']} ${i['lastName']}';
          if (name.toLowerCase().contains(q) || i['email'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
    else if (type == 'courses') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          final code = i['subject'] + i['number'];
          if (code.toLowerCase().contains(q) || i['title'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
    else if (type == 'sections') {
      setState(() {
        filteredInfo = curInfo;
      });
    }
    else if (type == 'programs') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          if (i['name'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
    else if (type == 'users') {
      setState(() {
        filteredInfo = curInfo.where((i) {
          if (i == null) return false;
          final name = '${i['firstName']} ${i['lastName']}';
          if (name.toLowerCase().contains(q) || i['login'].toLowerCase().contains(q) || i['email'].toLowerCase().contains(q)) {
            return true;
          }
          return false;
        }).toList();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    curInfo = widget.information;
    getFilteredInfo();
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
        title: Text('${widget.title}', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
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
                Navigator.pop(context);
              }
            ),
            ListTile(
              title: Text('Course Catalog', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => CourseCatalogPage(userId: widget.userId, role: widget.role)));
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminPage(
                            userId: widget.userId,
                            role: widget.role,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Back to Admin',
                      style: TextStyle(
                        color: theme.colorScheme.secondary,
                        fontSize: 16,
                        decoration: TextDecoration.underline,
                        decorationColor: theme.colorScheme.primary,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsGeometry.all(8),
                    child: ElevatedButton(
                      onPressed: () async {
                        dynamic result;
                        if (widget.pageType == 'departments') {
                          result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                          DepartmentsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        } 
                        else if (widget.pageType == 'terms') {
                          result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                          TermsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        }
                        else if (widget.pageType == 'instructors') {
                          result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                          InstructorsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        }
                        else if (widget.pageType == 'courses') {
                          result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                          CoursesPage(userId: widget.userId, role: widget.role, method: 'post')));
                        }
                        // else if (widget.pageType == 'sections') {
                        //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                        //   InstructorsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        // }
                        // else if (widget.pageType == 'programs') {
                        //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                        //   InstructorsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        // }
                        // else if (widget.pageType == 'users') {
                        //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                        //   InstructorsPage(userId: widget.userId, role: widget.role, method: 'post')));
                        // }
                        if (!mounted || result == null) return;

                          setState(() {
                            curInfo.add(result['response']);
                            filteredInfo.add(result['response']);
                          });
                          getFilteredInfo();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary
                      ),
                      child: Text('Create +', style: TextStyle(color: theme.colorScheme.secondary),)
                    ),
                  ),
                ],
              ),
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
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: searchController,
                          decoration: const InputDecoration(labelText: 'Search'),
                          style: TextStyle(color: theme.colorScheme.secondary),
                          keyboardType: TextInputType.text,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          query = searchController.text;
                          getFilteredInfo();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary
                        ),
                        child: Text('Search', style: TextStyle(color: theme.colorScheme.secondary),)
                      ),
                    ],
                  ),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: filteredInfo.length,
                itemBuilder: (context, index) {
                  final info = filteredInfo[index];

                  return Padding(
                    padding: EdgeInsets.only(left: 24, right:24, bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border(
                          left: BorderSide(
                            color: theme.colorScheme.primary,
                            width: 4
                          ),
                        )
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.pageType == 'departments')
                          Expanded( // department list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['name']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Code:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['code']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'terms')
                          Expanded( // terms list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['name']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Classes:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${DateFormat('MMM d, yyyy').format(DateTime.parse(info['startDate'] as String))} - '
                                  '${DateFormat('MMM d, yyyy').format(DateTime.parse(info['endDate'] as String))}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Registration:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${DateFormat('MMM d, yyyy').format(DateTime.parse(info['registrationOpens'] as String))} - '
                                  '${DateFormat('MMM d, yyyy').format(DateTime.parse(info['registrationCloses'] as String))}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'instructors')
                          Expanded( // instructors list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['firstName']} ${info['lastName']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Email:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['email']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'courses')
                          Expanded( // courses list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['title']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Code:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['subject']}${info['number']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Credits:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['credits']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Department:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['departmentId']['name']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'sections')
                          Expanded( // sections list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['courseId']['title']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Code:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['courseId']['code']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Section:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['sectionNumber']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Term:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['termId']['name']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Seats:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['enrolledCount']}/${info['capacity']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Status:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['status']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Roster:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'put roster textbutton here',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'programs')
                          Expanded( // programs list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['name']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Type:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['degree'] != null ? (info['degree'] + ' ' ) : ''}${info['type']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Catalog:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['catalogYear']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Credits:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['totalCredits']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          )
                          else if (widget.pageType == 'users')
                          Expanded( // users list
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${info['firstName']} ${info['lastName']}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Login:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['login']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Email:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['email'] ?? '---'}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Role:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['role']}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  'Programs:',
                                  style: TextStyle(fontSize: 12, color: theme.colorScheme.tertiary),
                                  textAlign: TextAlign.left,
                                ),
                                Text(
                                  '${info['declarations'].length}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ElevatedButton(
                                onPressed: () async {
                                  dynamic result;
                                  if (widget.pageType == 'departments') {
                                    result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                    DepartmentsPage(userId: widget.userId, department: info, role: widget.role, method: 'patch')));
                                  }
                                  else if (widget.pageType == 'terms') {
                                    result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                    TermsPage(userId: widget.userId, term: info, role: widget.role, method: 'patch')));
                                  }
                                  else if (widget.pageType == 'instructors') {
                                    result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                    InstructorsPage(userId: widget.userId, instructor: info, role: widget.role, method: 'patch')));
                                  }
                                  else if (widget.pageType == 'courses') {
                                    result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                    CoursesPage(userId: widget.userId, course: info, role: widget.role, method: 'patch')));
                                    if (!mounted || result['response'] == null) return;
                                    setState(() {
                                      for (final key in result['response'].keys) {
                                        if (key != 'prereqs' && key != 'departmentId') {
                                          info[key] = result?['response'][key];
                                        }
                                        else if (key == 'departmentId') {
                                          info[key] = result['department'];
                                        }
                                      }
                                    });
                                    getFilteredInfo();
                                  }
                                  // else if (widget.pageType == 'sections') {
                                  //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                  //   InstructorsPage(userId: widget.userId, section: info, role: widget.role, method: 'patch')));
                                  // }
                                  // else if (widget.pageType == 'programs') {
                                  //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                  //   TermsPage(userId: widget.userId, program: info, role: widget.role, method: 'patch')));
                                  // }
                                  // else if (widget.pageType == 'users') {
                                  //   result = await Navigator.push(context, MaterialPageRoute(builder: (context) => 
                                  //   InstructorsPage(userId: widget.userId, user: info, role: widget.role, method: 'patch')));
                                  // }
                                  if (widget.pageType != 'courses') {
                                    if (!mounted || result == null) return;
                                    setState(() {
                                      for (final key in result['response'].keys) {
                                        info[key] = result[key];
                                      }
                                    });
                                    getFilteredInfo();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.secondary,
                                  shape: const CircleBorder(),
                                  padding: EdgeInsets.zero,
                                  fixedSize: const Size(40, 40),
                                ),
                                child: const Icon(Icons.edit),
                              ),
                              const SizedBox(height: 8,),
                              ElevatedButton(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: theme.colorScheme.primaryContainer,
                                      title: Text('Delete?', style: TextStyle(color: theme.colorScheme.secondary)),
                                      content: Text('Are you sure you want to delete this?', style: TextStyle(color: theme.colorScheme.secondary)),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    )
                                  );

                                  if (confirmed != true || !context.mounted) return;

                                  try {
                                    final response = await adminService.delete(info['_id'], widget.pageType);
                                    
                                    if (!context.mounted) return;

                                    if (response.statusCode >= 200 && response.statusCode < 300) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Successfully deleted.')),
                                      );
                                      setState(() {
                                        filteredInfo.remove(info);
                                        curInfo.remove(info);
                                      });
                                    } else {
                                      debugPrint('Request failed: ${response.statusCode} ${response.body}');
                                    }
                                  } catch (e) {
                                    debugPrint('Could not load user: $e');
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.secondary,
                                  shape: const CircleBorder(),
                                  padding: EdgeInsets.zero,
                                  fixedSize: const Size(40, 40),
                                ),
                                child: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ],
                      ), 
                    )
                  );
                }
              ),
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
                      Text(
                          '${widget.pageType} test',
                          textAlign: TextAlign.left,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                      ),
                      Wrap(
                        children: [
                          Text(
                            '${filteredInfo.isNotEmpty ? filteredInfo : widget.information}',
                            textAlign: TextAlign.left,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
                          ),
                        ],
                      )
                    ]
                  )
                )
              ),
            ],
          )
        )
      )
    );
  }
}