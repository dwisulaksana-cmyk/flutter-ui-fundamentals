// Nama: Made Dwi Sulaksana
// NIM : 2415051047

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_data_source.dart';

void main() {
  test('CourseProvider completes CRUD and removes deleted favorites', () async {
    final provider = CourseProvider(
      CourseRepository(
        _TestCourseDataSource([
          const Course(
            id: 1,
            code: 'PTI101',
            title: 'Pemrograman Mobile',
            credits: 3,
            status: 'active',
          ),
        ]),
      ),
    );

    await provider.loadCourses();
    expect(provider.courses, hasLength(1));

    final created = Course(
      code: 'PTI102',
      title: 'Struktur Data',
      credits: 3,
      status: 'planned',
    );
    expect(await provider.createCourse(created), isTrue);

    final savedCourse = provider.courses.singleWhere(
      (course) => course.code == created.code,
    );
    final updatedCourse = Course(
      id: savedCourse.id,
      code: savedCourse.code,
      title: 'Struktur Data Lanjut',
      credits: 4,
      status: 'active',
    );
    expect(await provider.updateCourse(savedCourse.id!, updatedCourse), isTrue);
    expect(provider.courses.last.title, 'Struktur Data Lanjut');

    provider.toggleFavorite(updatedCourse.code);
    expect(provider.isFavorite(updatedCourse.code), isTrue);
    expect(
      await provider.deleteCourse(savedCourse.id!, updatedCourse.code),
      isTrue,
    );
    expect(
      provider.courses.any((course) => course.id == savedCourse.id),
      isFalse,
    );
    expect(provider.isFavorite(updatedCourse.code), isFalse);
    expect(provider.isSaving, isFalse);
  });

  testWidgets('identity and favorites remain visible after refresh', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dataSource = _TestCourseDataSource([
      const Course(
        id: 1,
        code: 'PTI101',
        title: 'Pemrograman Mobile',
        credits: 3,
        status: 'active',
      ),
    ]);
    final provider = CourseProvider(CourseRepository(dataSource));

    await provider.loadCourses();
    provider.toggleFavorite('PTI101');
    await provider.loadCourses();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const CourseExplorerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Made Dwi Sulaksana'), findsOneWidget);
    expect(find.text('NIM: 2415051047'), findsOneWidget);
    expect(find.text('Total Course Favorit'), findsOneWidget);
    expect(provider.favoriteCount, 1);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Pemrograman Mobile'), findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Pemrograman Mobile'), findsOneWidget);

    tester.view.physicalSize = const Size(1600, 1200);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}

class _TestCourseDataSource implements CourseDataSource {
  _TestCourseDataSource(this._courses);

  final List<Course> _courses;

  @override
  Future<List<Course>> getCourses() async => List.of(_courses);

  @override
  Future<Course> createCourse(Course course) async {
    final createdCourse = Course(
      id: (_courses.length + 1),
      code: course.code,
      title: course.title,
      credits: course.credits,
      status: course.status,
    );
    _courses.add(createdCourse);
    return createdCourse;
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    final index = _courses.indexWhere((current) => current.id == id);
    if (index == -1) throw StateError('Course id $id tidak ditemukan');
    _courses[index] = course;
  }

  @override
  Future<void> deleteCourse(int id) async {
    _courses.removeWhere((course) => course.id == id);
  }
}
