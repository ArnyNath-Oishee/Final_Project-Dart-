import 'package:exam_preparation_checklist/material.dart';

class Course {
  int? id;
  String name;
  List<Note> notes;

  Course({this.id, required this.name, this.notes = const []});
}
