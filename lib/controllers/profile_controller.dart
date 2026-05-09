import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/instructor_model.dart';
import '../models/student_model.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- State Management ---
  final Rx<StudentModel?> currentStudent = Rx<StudentModel?>(null);
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxInt calculatedCompleteness = 0.obs;

  // --- Edit Form Controllers ---
  late TextEditingController firstNameController;
  late TextEditingController fatherNameController;
  late TextEditingController lastNameController;
  late TextEditingController majorController;
  late TextEditingController universityController;
  late TextEditingController universityNameController;
  late TextEditingController gpaController;
  late TextEditingController aboutController;
  late TextEditingController phoneController;
  late TextEditingController linkedInController;
  late TextEditingController cvController;
  
  final RxList<TextEditingController> skillControllers = <TextEditingController>[].obs;
  final RxBool isAvailableEdit = true.obs;

  // --- Lifecycle ---
  @override
  void onInit() {
    super.onInit();
    firstNameController = TextEditingController();
    fatherNameController = TextEditingController();
    lastNameController = TextEditingController();
    majorController = TextEditingController();
    universityController = TextEditingController();
    universityNameController = TextEditingController();
    gpaController = TextEditingController();
    aboutController = TextEditingController();
    phoneController = TextEditingController();
    linkedInController = TextEditingController();
    cvController = TextEditingController();

    fetchUserProfile();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    fatherNameController.dispose();
    lastNameController.dispose();
    majorController.dispose();
    universityController.dispose();
    universityNameController.dispose();
    gpaController.dispose();
    aboutController.dispose();
    phoneController.dispose();
    linkedInController.dispose();
    cvController.dispose();
    for (var controller in skillControllers) {
      controller.dispose();
    }
    super.onClose();
  }

  // --- Fetch Logic ---
  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        // Handle not logged in state
        isLoading.value = false;
        return;
      }

      var docSnapshot = await _firestore.collection('Students').doc(user.uid).get();
      if (!docSnapshot.exists) {
        docSnapshot = await _firestore.collection('StudentModel').doc(user.uid).get();
      }
      if (!docSnapshot.exists) {
        docSnapshot = await _firestore.collection('students').doc(user.uid).get();
      }

      if (docSnapshot.exists) {
        final student = StudentModel.fromMap(docSnapshot.data()!, docSnapshot.id);
        currentStudent.value = student;
        _calculateCompleteness(student);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch profile data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --- Dynamic Calculations ---
  void _calculateCompleteness(StudentModel student) {
    int totalFields = 8;
    int filledFields = 0;

    if (student.firstName.isNotEmpty) filledFields++;
    if (student.major.isNotEmpty) filledFields++;
    if (student.university.isNotEmpty) filledFields++;
    if (student.about.isNotEmpty) filledFields++;
    if (student.skills.isNotEmpty) filledFields++;
    if (student.linkedInUrl.isNotEmpty) filledFields++;
    if (student.cvUrl.isNotEmpty) filledFields++;
    if (student.phone.isNotEmpty) filledFields++;

    calculatedCompleteness.value = ((filledFields / totalFields) * 100).toInt();
  }

  // --- Update Logic ---
  Future<void> updateUserProfile(StudentModel updatedData) async {
    try {
      isSaving.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception("User not authenticated.");
      }

      final studentDoc = await _firestore.collection('Students').doc(user.uid).get();
      if (studentDoc.exists) {
        await _firestore.collection('Students').doc(user.uid).update(updatedData.toMap());
      } else {
        await _firestore.collection('StudentModel').doc(user.uid).update(updatedData.toMap());
      }

      // Update local state to reflect changes immediately
      currentStudent.value = updatedData;
      _calculateCompleteness(updatedData);

      Get.back(); // Navigate back only on success

      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  // --- Edit Profile Data Preparation ---
  void initEditData() {
    final student = currentStudent.value;
    if (student == null) return;
    
    firstNameController.text = student.firstName;
    fatherNameController.text = student.fatherName;
    lastNameController.text = student.lastName;
    majorController.text = student.major;
    universityController.text = student.university;
    universityNameController.text = student.universityName;
    gpaController.text = student.gpa.toString();
    aboutController.text = student.about;
    phoneController.text = student.phone;
    linkedInController.text = student.linkedInUrl;
    cvController.text = student.cvUrl;
    isAvailableEdit.value = student.isAvailable;

    // Prepare dynamic skill controllers
    for (var c in skillControllers) {
      c.dispose();
    }
    skillControllers.clear();
    for (var skill in student.skills) {
      skillControllers.add(TextEditingController(text: skill));
    }
  }

  void addSkillField() {
    skillControllers.add(TextEditingController());
  }

  void removeSkillField(int index) {
    skillControllers[index].dispose();
    skillControllers.removeAt(index);
  }

  // --- Save Edited Profile ---
  Future<void> saveEditedProfile() async {
    if (isSaving.value) return; // Prevent multiple clicks
    
    final current = currentStudent.value;
    if (current == null) return;

    List<String> updatedSkills = skillControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    double parsedGpa = double.tryParse(gpaController.text.trim()) ?? current.gpa;

    final updatedStudent = StudentModel(
      id: current.id,
      firstName: firstNameController.text.trim(),
      fatherName: fatherNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      major: majorController.text.trim(),
      university: universityController.text.trim(),
      universityName: universityNameController.text.trim(),
      gpa: parsedGpa,
      email: current.email, // Kept intact, not editable here
      phone: phoneController.text.trim(),
      isProfileComplete: current.isProfileComplete,
      isAvailable: isAvailableEdit.value,
      about: aboutController.text.trim(),
      graduationYear: current.graduationYear,
      skills: updatedSkills,
      linkedInUrl: linkedInController.text.trim(),
      cvUrl: cvController.text.trim(),
      profileCompleteness: current.profileCompleteness,
      instructorId: current.instructorId, // Prevent direct assignment, wait for request approval
    );

    await updateUserProfile(updatedStudent);
  }

  // --- Logout Logic ---
  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed('/welcome');
  }

  // --- URL Launcher Logic ---
  Future<void> launchProfileUrl(String urlString, String name) async {
    if (urlString.trim().isEmpty) {
      Get.snackbar(
        'Missing Link', 
        'Please edit your profile to add your $name.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        Get.snackbar('Error', 'Could not launch $urlString', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Invalid URL format.', snackPosition: SnackPosition.BOTTOM);
    }
  }
}