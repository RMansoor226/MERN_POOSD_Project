import 'dart:convert';

import 'package:flutter_application_1/pages/course_catalog_page.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/pages/class_search_page.dart';
import 'package:flutter_application_1/pages/programs_page.dart';

import '../../services/auth_service.dart';
import '../../services/admin_service.dart';

class TermsPage extends StatefulWidget {
  const TermsPage({
    super.key,
    required this.userId,
    required this.role,
    required this.method,
    this.term,
  });

  final String userId;
  final String role;
  final String method;
  final dynamic term;

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  final authService = AuthService();
  final adminService = AdminService();

  final nameController = TextEditingController();
  final yearController = TextEditingController();

  static const seasons = ['fall', 'spring', 'summer'];
  DateTime? startDate;
  DateTime? endDate;
  String? selectedSeason;
  DateTime? registrationOpens;
  DateTime? registrationCloses;

  @override
  void initState() {
    super.initState();

    if (widget.term != null) {
      nameController.text = widget.term['name']?.toString() ?? '';
      yearController.text = widget.term['year']?.toString() ?? '';

      final savedSeason = widget.term['season']?.toString();
      if (seasons.contains(savedSeason)) {
        selectedSeason = savedSeason;
      }

      startDate = _parseDate(widget.term['startDate']);
      endDate = _parseDate(widget.term['endDate']);
      registrationOpens = _parseDate(widget.term['registrationOpens']);
      registrationCloses = _parseDate(widget.term['registrationCloses']);
    }
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  @override
  void dispose() {
    nameController.dispose();
    yearController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    DateTime? currentDate,
    ValueChanged<DateTime> onSelected,
  ) async {
    final date = await showDatePicker(
    context: context,
    initialDate: currentDate ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    builder: (context, child) {
      final theme = Theme.of(context);
      return Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            onSurface: Colors.white, // Calendar text
            onPrimary: Colors.white, // Text on the selected date
          ),
          datePickerTheme: theme.datePickerTheme.copyWith(
            backgroundColor: Colors.grey.shade900,
            headerForegroundColor: Colors.white,
            yearForegroundColor: const WidgetStatePropertyAll(Colors.white),
          ),
        ),
        child: child!,
      );
    },
  );

    if (date != null && mounted) {
      setState(() => onSelected(date));
    }
  }

  String _dateText(DateTime? date) {
    if (date == null) return 'Select date';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _dateField(String label, DateTime? date, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Text(
            _dateText(date),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  String formatDate(DateTime? date) {
    if (date == null) return '';

    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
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
        title: Text('Edit Term', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextFormField(
                  controller: yearController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Year'),
                  keyboardType: TextInputType.number,
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedSeason,
                  decoration: const InputDecoration(labelText: 'Season'),
                  dropdownColor: theme.colorScheme.primaryContainer,
                  style: const TextStyle(color: Colors.white),
                  items: seasons.map((season) {
                    return DropdownMenuItem<String>(
                      value: season,
                      child: Text(season),
                    );
                  }).toList(),
                  onChanged: (season) {
                    setState(() => selectedSeason = season);
                  },
                ),
                const SizedBox(height: 16),

                _dateField(
                  'Start date',
                  startDate,
                  () => _pickDate(
                    startDate,
                    (date) => startDate = date,
                  ),
                ),
                _dateField(
                  'End date',
                  endDate,
                  () => _pickDate(
                    endDate,
                    (date) => endDate = date,
                  ),
                ),
                _dateField(
                  'Registration open',
                  registrationOpens,
                  () => _pickDate(
                    registrationOpens,
                    (date) => registrationOpens = date,
                  ),
                ),
                _dateField(
                  'Registration closes',
                  registrationCloses,
                  () => _pickDate(
                    registrationCloses,
                    (date) => registrationCloses = date,
                  ),
                ),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed:() async {
                        bool ready = true;

                        if (nameController.text.trim().isEmpty ||
                          yearController.text.trim().isEmpty ||
                          selectedSeason == null ||
                          startDate == null ||
                          endDate == null ||
                          registrationOpens == null ||
                          registrationCloses == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please complete all fields.')),
                        );
                        ready = false;
                      }

                      if (ready) {
                        try {
                          dynamic response;

                          if (widget.method == 'patch') {
                            response = await adminService.patchTerm(
                              id: widget.term['_id'],
                              name: nameController.text,
                              startDate: formatDate(startDate),
                              endDate: formatDate(endDate),
                              regOpens: formatDate(registrationOpens),
                              regCloses: formatDate(registrationCloses),
                              season: selectedSeason!.toLowerCase(),
                              year: int.parse(yearController.text),
                            );
                          } else {
                            response = await adminService.postTerm(
                              name: nameController.text,
                              startDate: formatDate(startDate),
                              endDate: formatDate(endDate),
                              regOpens: formatDate(registrationOpens),
                              regCloses: formatDate(registrationCloses),
                              season: selectedSeason!.toLowerCase(),
                              year: int.parse(yearController.text),
                            );
                          }

                          if (!context.mounted) return;

                          if (response.statusCode >= 200 && response.statusCode < 300) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(widget.method == 'patch' ? 'Term updated' : 'Term created')),
                            );

                            Navigator.pop(context, {
                              'name': nameController.text.trim(),
                              'year': yearController.text.trim(),
                              'season': selectedSeason!,
                              'startDate': startDate!.toIso8601String(),
                              'endDate': endDate!.toIso8601String(),
                              'registrationOpens': registrationOpens!.toIso8601String(),
                              'registrationCloses': registrationCloses!.toIso8601String(),
                              'response': jsonDecode(response.body)
                            });
                          } else {
                            debugPrint('Request failed: ${response.statusCode} ${response.body}');
                            final error = jsonDecode(response.body);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${error['error']}: ${error['details']}')),
                            );
                          }
                          } catch (e) {
                            debugPrint('Could not load user: $e');
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                      ),
                      child: Text(
                        widget.method != 'patch' ? 'Create Term' : 'Save Changes',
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
