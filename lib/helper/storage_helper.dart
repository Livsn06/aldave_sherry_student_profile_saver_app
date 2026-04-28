import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_profile.dart';

class StorageHelper {
  static const String _profilesKey = 'student_profiles';

  // Save string list (raw JSON strings)
  static Future<void> setStringList(List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_profilesKey, value);
  }

  // Get string list from storage
  static Future<List<String>> getStringList() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_profilesKey) ?? <String>[];
  }

  // Save a list of student profiles
  static Future<void> saveStudentProfiles(List<StudentProfile> profiles) async {
    final jsonList = profiles.map((profile) => profile.toJsonString()).toList();
    await setStringList(jsonList);
  }

  // Load stored student profiles
  static Future<List<StudentProfile>> loadStudentProfiles() async {
    final jsonList = await getStringList();
    return jsonList.map(StudentProfile.fromJsonString).toList(growable: true);
  }

  // Clear all student profile data
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profilesKey);
  }
}
