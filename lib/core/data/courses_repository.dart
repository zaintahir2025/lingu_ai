import '../models/language_course.dart';
import 'courses/de_course.dart';
import 'courses/en_course.dart';
import 'courses/es_course.dart';
import 'courses/fr_course.dart';
import 'courses/ja_course.dart';

class CoursesRepository {
  CoursesRepository._();

  static const List<LanguageCourse> allCourses = [
    englishCourse,
    spanishCourse,
    frenchCourse,
    japaneseCourse,
    germanCourse,
  ];

  static LanguageCourse byCode(String code) {
    return allCourses.firstWhere(
      (c) => c.code == code,
      orElse: () => englishCourse,
    );
  }
}
