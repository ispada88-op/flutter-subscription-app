import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io' show Platform, Directory;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../domain/entities/financial_record_entity.dart';

class LocalDataSource {
  Database? _database;
  
  // ذاكرة مؤقتة لنسخة الويب لتجنب انهيار المتصفح
  final List<FinancialRecordEntity> _webRecords = [];

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    // منع استدعاء أوامر النظام في بيئة الويب نهائياً
    if (kIsWeb) {
      throw UnsupportedError('لا يمكن تهيئة SQLite على متصفح الويب.');
    }

    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final directory = Directory('${Platform.environment['USERPROFILE']}\\Documents\\FinancialPlanner');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    String path = join(directory.path, 'financial_data_v3.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE records(
            id TEXT PRIMARY KEY,
            title TEXT,
            amount REAL,
            type TEXT,
            date TEXT,
            currency TEXT,
            profile TEXT
          )
        ''');
      },
    );
  }

  Future<void> saveRecord(FinancialRecordEntity record) async {
    if (kIsWeb) {
      final index = _webRecords.indexWhere((r) => r.id == record.id);
      if (index >= 0) {
        _webRecords[index] = record;
      } else {
        _webRecords.add(record);
      }
      return;
    }
    
    final db = await database;
    await db.insert(
      'records', 
      record.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.replace
    );
  }

  Future<List<FinancialRecordEntity>> getRecords() async {
    if (kIsWeb) {
      return List.from(_webRecords);
    }
    
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('records');
    return maps.map((map) => FinancialRecordEntity.fromMap(map)).toList();
  }

  Future<void> deleteRecord(String id) async {
    if (kIsWeb) {
      _webRecords.removeWhere((r) => r.id == id);
      return;
    }
    
    final db = await database;
    await db.delete('records', where: 'id = ?', whereArgs: [id]);
  }
}