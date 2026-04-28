import 'package:aldave_sherry_student_profile_saver_app/screens/profile-list.dart';
import 'package:flutter/material.dart';
import 'helper/storage_helper.dart';
import 'models/student_profile.dart';

void main() {
  runApp(const StudentProfileSaverApp());
}

class StudentProfileSaverApp extends StatelessWidget {
  const StudentProfileSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Profile Saver',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const StudentProfilePage(),
    );
  }
}
