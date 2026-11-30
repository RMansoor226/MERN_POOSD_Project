import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

class AdminService {
  static String get _baseUrl => dotenv.get('BASE_URL');
  static const _storage = FlutterSecureStorage();

  // get departments
  Future<http.Response> getDepartments() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/departments',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // patch department
  Future<http.Response> patchDepartment(String id, String code, String name) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/departments/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'code': code,
        'name': name
      }),
    );
  }

  // post department
  Future<http.Response> postDepartment(String code, String name) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/departments',
    );

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'code': code,
        'name': name
      }),
    );
  }

  // delete department
  Future<http.Response> deleteDepartment(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/departments/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get terms
  Future<http.Response> getTerms() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/terms',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> patchTerm({
    required String id,
    required String name,
    required String startDate,
    required String endDate,
    required String regOpens,
    required String regCloses,
    required String season,
    required int year,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/terms/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'registrationOpens': regOpens,
        'registrationCloses': regCloses,
        'season': season,
        'year': year,
      }),
    );
  }

  Future<http.Response> postTerm({
    required String name,
    required String startDate,
    required String endDate,
    required String regOpens,
    required String regCloses,
    required String season,
    required int year,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/terms',
    );

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'startDate': startDate,
        'endDate': endDate,
        'registrationOpens': regOpens,
        'registrationCloses': regCloses,
        'season': season,
        'year': year,
      }),
    );
  }

  Future<http.Response> deleteTerm(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/terms/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get instructors
  Future<http.Response> getInstructors() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/instructors',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> postInstructor({
    required String firstName,
    required String lastName,
    String? email,
    String? title,
    String? departmentId,
    String? userId,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/instructors',
    );

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email ?? '',
        'title': title ?? '',
        'departmentId': ?departmentId,
        'userId': ?userId,
      }),
    );
  }

  Future<http.Response> patchInstructor({
    required String id,
    required String firstName,
    required String lastName,
    String? email,
    String? title,
    String? departmentId,
    String? userId,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/instructors/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email ?? '',
        'title': title ?? '',
        'departmentId': ?departmentId,
        'userId': ?userId,
      }),
    );
  }

  Future<http.Response> deleteInstructor(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/instructors/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get courses
  Future<http.Response> getCourses() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/courses',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> postCourses({
    required String subject,
    required String number,
    required String title,
    required int credits,
    String description = '',
    String? departmentId,
    List<dynamic> attributes = const [],
    Object? prereqs,
    List<dynamic> coreqs = const [],
    String prereqText = '',
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse('$_baseUrl/api/courses');

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'subject': subject,
        'number': number,
        'title': title,
        'credits': credits,
        'description': description,
        'departmentId': ?departmentId,
        'attributes': attributes,
        'prereqs': ?prereqs,
        'coreqs': coreqs,
        'prereqText': prereqText,
      }),
    );
  }

  Future<http.Response> patchCourses({
    required String id,
    String? subject,
    String? number,
    String? title,
    int? credits,
    String? description,
    String? departmentId,
    List<dynamic>? attributes,
    Object? prereqs,
    List<dynamic>? coreqs,
    String? prereqText,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/courses/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'subject': subject,
        'number': number,
        'title': title,
        'credits': credits,
        'description': description,
        'departmentId': ?departmentId,
        'attributes': attributes,
        'prereqs': ?prereqs,
        'coreqs': coreqs,
        'prereqText': prereqText,
      }),
    );
  }
  
  Future<http.Response> deleteCourses(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/courses/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get sections
  Future<http.Response> getSections() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/sections',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> postSection({
    required String courseId,
    required String termId,
    required String sectionNumber,
    required String crn,
    List<String> instructorIds = const [],
    List<dynamic> meetings = const [],
    String modality = 'in-person',
    required int capacity,
    int enrolledCount = 0,
    int waitlistCapacity = 0,
    int waitlistCount = 0,
    String status = 'open',
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse('$_baseUrl/api/sections');

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'courseId': courseId,
        'termId': termId,
        'sectionNumber': sectionNumber,
        'crn': crn,
        'instructorIds': instructorIds,
        'meetings': meetings,
        'modality': modality,
        'capacity': capacity,
        'enrolledCount': enrolledCount,
        'waitlistCapacity': waitlistCapacity,
        'waitlistCount': waitlistCount,
        'status': status,
      }),
    );
  }

  Future<http.Response> patchSections(
    String id, {
    required String courseId,
    required String termId,
    required String sectionNumber,
    required String crn,
    List<String> instructorIds = const [],
    List<dynamic> meetings = const [],
    String modality = 'in-person',
    required int capacity,
    int enrolledCount = 0,
    int waitlistCapacity = 0,
    int waitlistCount = 0,
    String status = 'open',
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/sections/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'courseId': courseId,
        'termId': termId,
        'sectionNumber': sectionNumber,
        'crn': crn,
        'instructorIds': instructorIds,
        'meetings': meetings,
        'modality': modality,
        'capacity': capacity,
        'enrolledCount': enrolledCount,
        'waitlistCapacity': waitlistCapacity,
        'waitlistCount': waitlistCount,
        'status': status,
      }),
    );
  }
  
  Future<http.Response> deleteSections(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/sections/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get programs
  Future<http.Response> getPrograms() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/programs',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> postPrograms({
    required String name,
    required String type,
    required String degree,
    required int catalogYear,
    int? totalCredits,
    String? departmentId,
    List<dynamic> requirements = const [],
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse('$_baseUrl/api/programs');

    return http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'type': type,
        'degree': degree,
        'departmentId': ?departmentId,
        'catalogYear': catalogYear,
        'totalCredits': ?totalCredits,
        'requirements': requirements,
      }),
    );
  }

  Future<http.Response> patchPrograms(
    String id, {
    required String name,
    required String type,
    required String degree,
    required int catalogYear,
    int? totalCredits,
    String? departmentId,
    List<dynamic> requirements = const [],
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/programs/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'type': type,
        'degree': degree,
        'departmentId': ?departmentId,
        'catalogYear': catalogYear,
        'totalCredits': ?totalCredits,
        'requirements': requirements,
      }),
    );
  }
  
  Future<http.Response> deletePrograms(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/programs/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  // get users
  Future<http.Response> getUsers() async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/users',
    );

    return http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> patchUser(
    String id, {
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/users/${Uri.encodeComponent(id)}',
    );

    return http.patch(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'firstName': ?firstName,
        'lastName': ?lastName,
        'email': ?email,
      }),
    );
  }

  Future<http.Response> deleteUser(String id) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/users/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.Response> delete(String id, String course) async {
    final token = await _storage.read(key: 'token');

    if (token == null) {
      throw StateError('No session token found. Please log in first.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/${Uri.encodeComponent(course)}/${Uri.encodeComponent(id)}',
    );

    return http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

}