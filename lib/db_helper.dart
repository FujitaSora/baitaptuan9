// lib/db_helper.dart
// SQLite helper - dùng cho Bài 2, 3, 4
// Có seed dữ liệu mẫu sẵn

import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'contacts.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT,
            avatar BLOB
          )
        ''');
      },
    );
  }

  // Seed 2 liên lạc mẫu khi DB còn trống
  Future<void> seedSampleData() async {
    final db = await database;
    final existing = await db.query('contacts');
    if (existing.isEmpty) {
      await db.insert('contacts', {
        'name': 'Nguyễn Văn An',
        'phone': '0901234567',
        'email': 'an.nguyen@gmail.com',
        'avatar': null,
      });
      await db.insert('contacts', {
        'name': 'Trần Thị Bình',
        'phone': '0912345678',
        'email': 'binh.tran@gmail.com',
        'avatar': null,
      });
    }
  }

  Future<int> insertContact(Map<String, dynamic> contact) async {
    final db = await database;
    return await db.insert('contacts', contact);
  }

  Future<List<Map<String, dynamic>>> getContacts({String? search}) async {
    final db = await database;
    if (search != null && search.isNotEmpty) {
      return await db.query(
        'contacts',
        where: 'name LIKE ? OR phone LIKE ?',
        whereArgs: ['%$search%', '%$search%'],
        orderBy: 'name ASC',
      );
    }
    return await db.query('contacts', orderBy: 'name ASC');
  }

  Future<int> updateContact(int id, Map<String, dynamic> contact) async {
    final db = await database;
    return await db.update(
      'contacts',
      contact,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getContactById(int id) async {
    final db = await database;
    final result = await db.query('contacts', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }
}