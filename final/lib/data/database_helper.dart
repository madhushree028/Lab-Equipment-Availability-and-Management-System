import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/equipment.dart';
import '../models/issue_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lab_equipment.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Equipment table
    await db.execute('''
      CREATE TABLE equipment (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        availableQuantity INTEGER NOT NULL,
        damagedQuantity INTEGER NOT NULL,
        imageUrl TEXT,
        category TEXT NOT NULL,
        location TEXT NOT NULL
      )
    ''');

    // Issue records table
    await db.execute('''
      CREATE TABLE issue_records (
        id TEXT PRIMARY KEY,
        studentName TEXT NOT NULL,
        studentId TEXT NOT NULL,
        equipmentId TEXT NOT NULL,
        equipmentName TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        issueDate TEXT NOT NULL,
        returnDate TEXT,
        purpose TEXT NOT NULL
      )
    ''');

    // Insert default admin user
    await db.insert('users', {
      'id': 'admin',
      'name': 'Admin User',
      'email': 'admin@college.edu',
      'password': '123456',
      'role': 'Faculty / Admin',
    });

    // Insert default student user
    await db.insert('users', {
      'id': 'student1',
      'name': 'Student User',
      'email': 'student@college.edu',
      'password': '123456',
      'role': 'Student',
    });
  }

  // User operations
  Future<void> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user);
  }

  Future<Map<String, dynamic>?> getUser(String id) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<bool> validateUser(String id, String password) async {
    final user = await getUser(id);
    if (user == null) return false;
    return user['password'] == password;
  }

  Future<bool> userExists(String id) async {
    final user = await getUser(id);
    return user != null;
  }

  // Equipment operations
  Future<void> insertEquipment(Equipment equipment) async {
    final db = await database;
    await db.insert('equipment', {
      'id': equipment.id,
      'name': equipment.name,
      'quantity': equipment.quantity,
      'availableQuantity': equipment.availableQuantity,
      'damagedQuantity': equipment.damagedQuantity,
      'imageUrl': equipment.imageUrl,
      'category': equipment.category,
      'location': equipment.location,
    });
  }

  Future<List<Equipment>> getAllEquipment() async {
    final db = await database;
    final results = await db.query('equipment');
    return results.map((map) => Equipment(
      id: map['id'] as String,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      availableQuantity: map['availableQuantity'] as int,
      damagedQuantity: map['damagedQuantity'] as int,
      imageUrl: map['imageUrl'] as String?,
      category: map['category'] as String,
      location: map['location'] as String,
    )).toList();
  }

  Future<void> updateEquipment(Equipment equipment) async {
    final db = await database;
    await db.update(
      'equipment',
      {
        'name': equipment.name,
        'quantity': equipment.quantity,
        'availableQuantity': equipment.availableQuantity,
        'damagedQuantity': equipment.damagedQuantity,
        'imageUrl': equipment.imageUrl,
        'category': equipment.category,
        'location': equipment.location,
      },
      where: 'id = ?',
      whereArgs: [equipment.id],
    );
  }

  Future<void> deleteEquipment(String id) async {
    final db = await database;
    await db.delete(
      'equipment',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Issue record operations
  Future<void> insertIssueRecord(IssueRecord record) async {
    final db = await database;
    await db.insert('issue_records', {
      'id': record.id,
      'studentName': record.studentName,
      'studentId': record.studentId,
      'equipmentId': record.equipmentId,
      'equipmentName': record.equipmentName,
      'quantity': record.quantity,
      'issueDate': record.issueDate.toIso8601String(),
      'returnDate': record.returnDate?.toIso8601String(),
      'purpose': record.purpose,
    });
  }

  Future<List<IssueRecord>> getAllIssueRecords() async {
    final db = await database;
    final results = await db.query('issue_records', orderBy: 'issueDate DESC');
    return results.map((map) => IssueRecord(
      id: map['id'] as String,
      studentName: map['studentName'] as String,
      studentId: map['studentId'] as String,
      equipmentId: map['equipmentId'] as String,
      equipmentName: map['equipmentName'] as String,
      quantity: map['quantity'] as int,
      issueDate: DateTime.parse(map['issueDate'] as String),
      returnDate: map['returnDate'] != null 
          ? DateTime.parse(map['returnDate'] as String) 
          : null,
      purpose: map['purpose'] as String,
    )).toList();
  }

  Future<void> updateIssueRecord(IssueRecord record) async {
    final db = await database;
    await db.update(
      'issue_records',
      {
        'returnDate': record.returnDate?.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteIssueRecord(String id) async {
    final db = await database;
    await db.delete(
      'issue_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
