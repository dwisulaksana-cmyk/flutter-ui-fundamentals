// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';

class CourseService {
  static const String _apiUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<Course>> loadCourses() async {
    final response = await http.get(Uri.parse(_apiUrl));

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception('HTTP ${response.statusCode}');
  }
}
