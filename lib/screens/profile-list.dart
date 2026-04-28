import 'package:aldave_sherry_student_profile_saver_app/helper/storage_helper.dart';
import 'package:aldave_sherry_student_profile_saver_app/models/student_profile.dart';
import 'package:flutter/material.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  final List<StudentProfile> _profiles = [];

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final loadedProfiles = await StorageHelper.loadStudentProfiles();
    setState(() {
      _profiles
        ..clear()
        ..addAll(loadedProfiles);
    });
  }

  Future<void> _saveProfiles() async {
    await StorageHelper.saveStudentProfiles(_profiles);
  }

  Future<void> _clearAllProfiles() async {
    await StorageHelper.clear();
    setState(() {
      _profiles.clear();
    });
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All profiles cleared')));
    }
  }

  Future<void> _deleteProfile(int index) async {
    setState(() {
      _profiles.removeAt(index);
    });
    await _saveProfiles();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile deleted')));
    }
  }

  Future<void> _addProfile() async {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final gradeController = TextEditingController();
    bool isEnrolled = false;

    final newProfile = await showModalBottomSheet<StudentProfile>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Student Profile',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Student Name'),
              ),
              TextField(
                controller: ageController,
                decoration: const InputDecoration(labelText: 'Student Age'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: gradeController,
                decoration: const InputDecoration(labelText: 'Grade Average'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              Row(
                children: [
                  const Text('Enrolled:'),
                  StatefulBuilder(
                    builder: (context, setLocalState) {
                      return Switch(
                        value: isEnrolled,
                        onChanged: (value) {
                          setLocalState(() {
                            isEnrolled = value;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      final age = int.tryParse(ageController.text.trim());
                      final grade = double.tryParse(
                        gradeController.text.trim(),
                      );

                      if (name.isEmpty || age == null || grade == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please complete the form with valid values',
                            ),
                          ),
                        );
                        return;
                      }

                      final profile = StudentProfile(
                        name: name,
                        age: age,
                        gradeAverage: grade,
                        isEnrolled: isEnrolled,
                      );
                      Navigator.of(context).pop(profile);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );

    if (newProfile == null) {
      return;
    }

    setState(() {
      _profiles.add(newProfile);
    });
    await _saveProfiles();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Student profile saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF5FF),
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: const Text('Student Profile Saver'),
        elevation: 2,
        backgroundColor: const Color(0xFF4B7BEC),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add profile',
            onPressed: _addProfile,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear all data',
            onPressed: _profiles.isEmpty ? null : _clearAllProfiles,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Student Profiles',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Keep multiple student records in local storage. Use the + icon to add a new profile and the trash icon to remove individual entries.',
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _profiles.isEmpty
                  ? Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Text(
                            'No student profiles saved yet. Tap + to add a profile.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _profiles.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final profile = _profiles[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            leading: CircleAvatar(
                              radius: 26,
                              backgroundColor: const Color(0xFF4B7BEC),
                              child: Text(
                                profile.name.isNotEmpty
                                    ? profile.name
                                          .trim()
                                          .split(' ')
                                          .map(
                                            (part) =>
                                                part.isNotEmpty ? part[0] : '',
                                          )
                                          .take(2)
                                          .join()
                                          .toUpperCase()
                                    : 'ST',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              profile.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Age: ${profile.age}   •   Grade: ${profile.gradeAverage.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(
                                          profile.isEnrolled
                                              ? 'Enrolled'
                                              : 'Not enrolled',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                        backgroundColor: profile.isEnrolled
                                            ? const Color(0xFF39A66D)
                                            : const Color(0xFF8A94A6),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                              ),
                              tooltip: 'Delete profile',
                              onPressed: () => _deleteProfile(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
