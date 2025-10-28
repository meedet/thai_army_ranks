import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/rank_model.dart';
import '../models/profile_model.dart';

class DatabaseHelper {
  static const String _databaseName = 'military_ranks.db';
  static const int _databaseVersion = 1;

  static const String ranksTable = 'ranks';
  static const String profileTable = 'profile';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $ranksTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        rank_name TEXT NOT NULL,
        rank_name_short TEXT,
        description TEXT,
        img_path TEXT,
        rank_index INTEGER NOT NULL
      )
    ''');

    // Create profile table
    await db.execute('''
      CREATE TABLE $profileTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        rank_id INTEGER,
        age INTEGER,
        code TEXT,
        FOREIGN KEY (rank_id) REFERENCES $ranksTable (id)
      )
    ''');

    await _loadInitialData(db);
  }

  Future<void> _loadInitialData(Database db) async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/initial_ranks.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      if (jsonData['ranks'] != null) {
        for (var rankJson in jsonData['ranks']) {
          final rank = RankModel.fromJson(rankJson);
          await db.insert(ranksTable, rank.toMap());
        }
        print('load ranks sccess');
      }

      if (jsonData['profile'] != null) {
        final profile = ProfileModel.fromJson(jsonData['profile']);
        await db.insert(profileTable, profile.toMap());
        print('load profile sccess');
      }


    } catch (e) {
      print('Error loading initial data: $e');
      await db.insert(profileTable, {
        'id': 1,
        'name': 'นายทหาร',
        'rank_id': null,
        'age': 25,
        'code': '123456789',
      });
    }
  }

  Future<int> insertRank(RankModel rank) async {
    Database db = await instance.database;
    return await db.insert(ranksTable, rank.toMap());
  }

  Future<List<RankModel>> getAllRanks() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ranksTable,
      orderBy: 'category, rank_index',
    );
    return List.generate(maps.length, (i) => RankModel.fromMap(maps[i]));
  }

  Future<List<RankModel>> getRanksByCategory(String category) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ranksTable,
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'rank_index',
    );
    return List.generate(maps.length, (i) => RankModel.fromMap(maps[i]));
  }

  Future<RankModel?> getRankById(int id) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      ranksTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return RankModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateRank(RankModel rank) async {
    Database db = await instance.database;
    return await db.update(
      ranksTable,
      rank.toMap(),
      where: 'id = ?',
      whereArgs: [rank.id],
    );
  }

  Future<int> deleteRank(int id) async {
    Database db = await instance.database;
    return await db.delete(ranksTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertProfile(ProfileModel profile) async {
    Database db = await instance.database;
    return await db.insert(
      profileTable,
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<ProfileModel?> getProfile() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      profileTable,
      where: 'id = ?',
      whereArgs: [1],
    );
    if (maps.isNotEmpty) {
      return ProfileModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProfile(ProfileModel profile) async {
    Database db = await instance.database;
    return await db.update(
      profileTable,
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> close() async {
    Database db = await instance.database;
    db.close();
  }
}
