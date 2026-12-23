import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database_helper.dart';
import '../data/sample_data.dart';
import '../models/equipment.dart';
import '../models/issue_record.dart';

class LabData extends ChangeNotifier {
  LabData() {
    // Synchronously initialize with sample items so equipment is NEVER empty on startup
    equipment = sampleEquipment.map((item) => item.copy()).toList();
    issues = sampleIssues.map((item) => item).toList();
    _initializeData();
  }

  List<Equipment> equipment = [];
  List<IssueRecord> issues = [];
  bool _isInitialized = false;
  bool _hasRegisteredStudent = false;
  String? _lastRegisteredEmail;

  // Global Registered Student Accounts (Persists across restarts & browser sessions via SharedPreferences)
  static final Map<String, String> _globalRegisteredStudents = {
    'm123@gmail.com': 'Madhu@123',
    'apollo@gmail.com': '123456',
    'student@gmail.com': '123456',
    'madhu@gmail.com': '123456',
  };

  Map<String, String> get registeredStudents => _globalRegisteredStudents;
  bool get hasRegisteredStudent => _hasRegisteredStudent || _globalRegisteredStudents.isNotEmpty;
  String? get lastRegisteredStudentEmail => _lastRegisteredEmail;

  bool isStudentRegistered(String email) {
    return _globalRegisteredStudents.containsKey(email.toLowerCase().trim());
  }

  Future<bool> registerStudent(String email, String password) async {
    final lower = email.toLowerCase().trim();
    if (_globalRegisteredStudents.containsKey(lower)) {
      return false;
    }
    _globalRegisteredStudents[lower] = password;
    _hasRegisteredStudent = true;
    _lastRegisteredEmail = lower;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('registered_students', jsonEncode(_globalRegisteredStudents));
      await prefs.setBool('has_registered_student', true);
      await prefs.setString('last_registered_student_email', lower);
    } catch (e) {
      debugPrint('Error saving registered student: $e');
    }
    return true;
  }

  bool validateStudent(String email, String password) {
    final lower = email.toLowerCase().trim();
    return _globalRegisteredStudents[lower] == password;
  }

  Future<void> _initializeData() async {
    if (_isInitialized) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Load Registered Students from persistent storage
      final studentsString = prefs.getString('registered_students');
      if (studentsString != null && studentsString.isNotEmpty) {
        final decoded = jsonDecode(studentsString) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _globalRegisteredStudents[key] = value.toString();
        });
      }
      _hasRegisteredStudent = prefs.getBool('has_registered_student') ?? _globalRegisteredStudents.isNotEmpty;
      _lastRegisteredEmail = prefs.getString('last_registered_student_email');

      // 2. Load Issues from persistent storage
      final issuesString = prefs.getString('lab_issues_list');
      if (issuesString != null && issuesString.isNotEmpty) {
        final List<dynamic> issuesJson = jsonDecode(issuesString);
        issues = issuesJson.map((i) => IssueRecord.fromMap(i as Map<String, dynamic>)).toList();
      } else {
        issues = sampleIssues.map((item) => item).toList();
        await prefs.setString('lab_issues_list', jsonEncode(issues.map((i) => i.toMap()).toList()));
      }

      // 3. Load Equipment from persistent storage
      final equipString = prefs.getString('lab_equipment_list');
      if (equipString != null && equipString.isNotEmpty) {
        final List<dynamic> equipJson = jsonDecode(equipString);
        equipment = equipJson.map((e) => Equipment.fromMap(e as Map<String, dynamic>)).toList();
        // Ensure every equipment item has total stock of 5
        for (var item in equipment) {
          if (item.quantity != 5) {
            final activeIssued = issues
                .where((i) => i.equipmentId == item.id && !i.isReturned)
                .fold(0, (sum, i) => sum + i.quantity);
            item.quantity = 5;
            item.availableQuantity = (5 - activeIssued - item.damagedQuantity).clamp(0, 5);
          }
        }
        await prefs.setString('lab_equipment_list', jsonEncode(equipment.map((e) => e.toMap()).toList()));
      } else {
        equipment = sampleEquipment.map((item) => item.copy()).toList();
        await prefs.setString('lab_equipment_list', jsonEncode(equipment.map((e) => e.toMap()).toList()));
      }
    } catch (e) {
      debugPrint('LabData prefs init fallback: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lab_equipment_list', jsonEncode(equipment.map((e) => e.toMap()).toList()));
      await prefs.setString('lab_issues_list', jsonEncode(issues.map((i) => i.toMap()).toList()));
    } catch (e) {
      debugPrint('Error saving state to prefs: $e');
    }
  }

  // Exact Stock Calculation Getters (Always Perfectly Balanced)
  int get totalEquipment => equipment.fold(0, (sum, item) => sum + item.quantity);
  
  int get availableEquipment => equipment.fold(0, (sum, item) => sum + item.availableQuantity);
  
  int get damagedEquipment => equipment.fold(0, (sum, item) => sum + item.damagedQuantity);

  int get issuedEquipment => equipment.fold(0, (sum, item) {
        final issued = item.quantity - item.availableQuantity - item.damagedQuantity;
        return sum + (issued > 0 ? issued : 0);
      });

  List<IssueRecord> get activeIssues => issues.where((item) => !item.isReturned).toList();

  Future<void> addEquipment(Equipment item) async {
    equipment.add(item);
    notifyListeners();
    await _saveState();
    try {
      final db = DatabaseHelper.instance;
      await db.insertEquipment(item);
    } catch (_) {}
  }

  Future<void> updateEquipment(Equipment updated) async {
    final index = equipment.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      equipment[index] = updated;
      notifyListeners();
      await _saveState();
    }
    try {
      final db = DatabaseHelper.instance;
      await db.updateEquipment(updated);
    } catch (_) {}
  }

  Future<void> deleteEquipment(String id) async {
    equipment.removeWhere((item) => item.id == id);
    notifyListeners();
    await _saveState();
    try {
      final db = DatabaseHelper.instance;
      await db.deleteEquipment(id);
    } catch (_) {}
  }

  Future<String?> issueEquipment({
    required String studentName,
    required String studentId,
    required Equipment item,
    required int quantity,
    required DateTime date,
    String purpose = 'Chemistry Lab Experiment',
  }) async {
    if (quantity > item.availableQuantity) {
      return 'Only ${item.availableQuantity} unit(s) are available.';
    }
    
    item.availableQuantity -= quantity;
    
    final record = IssueRecord(
      id: 'ISS-${DateTime.now().millisecondsSinceEpoch}',
      studentName: studentName,
      studentId: studentId,
      equipmentId: item.id,
      equipmentName: item.name,
      quantity: quantity,
      issueDate: date,
      purpose: purpose,
    );
    
    issues.insert(0, record);
    notifyListeners();
    await _saveState();

    try {
      final db = DatabaseHelper.instance;
      await db.insertIssueRecord(record);
      await db.updateEquipment(item);
    } catch (_) {}
    return null;
  }

  Future<void> returnEquipment(IssueRecord record) async {
    if (record.isReturned) return;
    
    final item = equipment.firstWhere((entry) => entry.id == record.equipmentId, orElse: () => equipment.first);
    item.availableQuantity = (item.availableQuantity + record.quantity).clamp(0, item.quantity - item.damagedQuantity);
    record.returnDate = DateTime.now();
    notifyListeners();
    await _saveState();
    
    try {
      final db = DatabaseHelper.instance;
      await db.updateEquipment(item);
      await db.updateIssueRecord(record);
    } catch (_) {}
  }

  /// Cancels/deletes an issue request record and restores available stock if active.
  Future<void> deleteIssueRecord(IssueRecord record) async {
    Equipment? restoredItem;
    if (!record.isReturned) {
      final idx = equipment.indexWhere((entry) => entry.id == record.equipmentId);
      if (idx != -1) {
        restoredItem = equipment[idx];
        restoredItem.availableQuantity =
            (restoredItem.availableQuantity + record.quantity).clamp(0, restoredItem.quantity - restoredItem.damagedQuantity);
      }
    }

    issues.removeWhere((entry) => entry.id == record.id);
    notifyListeners();
    await _saveState();

    try {
      final db = DatabaseHelper.instance;
      if (restoredItem != null) {
        await db.updateEquipment(restoredItem);
      }
      await db.deleteIssueRecord(record.id);
    } catch (_) {}
  }
}