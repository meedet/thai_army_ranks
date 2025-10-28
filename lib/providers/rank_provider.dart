import 'package:flutter/material.dart';
import '../models/rank_model.dart';
import '../helpers/database_helper.dart';

class RankProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<RankModel> _ranks = [];

  List<RankModel> get ranks => _ranks;

  List<RankModel> getRanksByCategory(String category) {
    return _ranks.where((rank) => rank.category == category).toList()
      ..sort((a, b) => a.rankIndex.compareTo(b.rankIndex));
  }

  bool _loaded = false;

  Future<void> loadRank() async {
    try {
      _ranks = await _dbHelper.getAllRanks();
      _loaded = true;
      notifyListeners();
    } catch (e) {
      print('เกิดข้อผิดพลาดในการโหลดข้อมูลโปรไฟล์: $e');
    }
  }

  List<RankModel> getRanksByCategorySorted(
    String category, {
    bool ascending = true,
  }) {
    if (_loaded == false) {
      loadRank();
    }
    final filteredRanks = _ranks
        .where((rank) => rank.category == category)
        .toList();
    if (ascending) {
      filteredRanks.sort((a, b) => a.rankIndex.compareTo(b.rankIndex));
    } else {
      filteredRanks.sort((a, b) => b.rankIndex.compareTo(a.rankIndex));
    }
    notifyListeners();
    return filteredRanks;
  }

  RankModel? getRankById(int id) {
    try {
      return _ranks.firstWhere((rank) => rank.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadRanks() async {
    try {
      _ranks = await _dbHelper.getAllRanks();
      notifyListeners();
    } catch (e) {
      print('เกิดข้อผิดพลาดในการโหลดข้อมูลยศ: $e');
    }
  }

  Future<bool> addRank(RankModel rank) async {
    try {
      final id = await _dbHelper.insertRank(rank);
      final newRank = rank.copyWith(id: id);
      _ranks.add(newRank);
      notifyListeners();
      return true;
    } catch (e) {
      print('เกิดข้อผิดพลาดในการเพิ่มยศใหม่: $e');
      return false;
    }
  }

  Future<bool> updateRank(RankModel rank) async {
    try {
      await _dbHelper.updateRank(rank);
      final index = _ranks.indexWhere((r) => r.id == rank.id);
      if (index != -1) {
        _ranks[index] = rank;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('เกิดข้อผิดพลาดในการแก้ไขยศ: $e');
      return false;
    }
  }

  Future<bool> deleteRank(int id) async {
    try {
      await _dbHelper.deleteRank(id);
      _ranks.removeWhere((rank) => rank.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      print('เกิดข้อผิดพลาดในการลบยศ: $e');
      return false;
    }
  }

  String getCategoryDisplayName(String category) {
    return RankModel.categoryNames[category] ?? category;
  }
}
