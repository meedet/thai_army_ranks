import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../models/rank_model.dart';
import '../helpers/database_helper.dart';

class ProfileProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  ProfileModel? _profile;
  RankModel? _currentRank;

  ProfileModel? get profile => _profile;
  RankModel? get currentRank => _currentRank;

  String get displayName {
    if (_profile == null) return 'ไม่มีข้อมูล';

    String name = _profile!.name;
    if (_currentRank != null && _currentRank!.rankNameShort != null) {
      return '${_currentRank!.rankNameShort}\n$name';
    }
    return name;
  }

  String get displayInfo {
    if (_profile == null) return '';

    List<String> info = [];
    if (_currentRank != null) {
      info.add('ยศ: ${_currentRank!.rankName}');
    }
    if (_profile!.age != null) {
      info.add('อายุ: ${_profile!.age} ปี');
    }
    if (_profile!.code != null && _profile!.code!.isNotEmpty) {
      info.add('รหัส: ${_profile!.code}');
    }

    return info.join('\n');
  }

  Future<void> loadProfile() async {

    try {
      _profile = await _dbHelper.getProfile();

      if (_profile?.rankId != null) {
        _currentRank = await _dbHelper.getRankById(_profile!.rankId!);
      } else {
        _currentRank = null;
      }

      notifyListeners();
    } catch (e) {
      print('เกิดข้อผิดพลาดในการโหลดข้อมูลโปรไฟล์: $e');
    } finally {
    }
  }

  Future<bool> updateProfile(ProfileModel newProfile) async {

    try {
      await _dbHelper.updateProfile(newProfile);
      _profile = newProfile;

      if (newProfile.rankId != null) {
        _currentRank = await _dbHelper.getRankById(newProfile.rankId!);
      } else {
        _currentRank = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('เกิดข้อผิดพลาดในการอัปเดตโปรไฟล์: $e');
      return false;
    } 
  }

  Future<bool> updateName(String name) async {
    if (_profile == null) return false;

    final updatedProfile = _profile!.copyWith(name: name);
    return await updateProfile(updatedProfile);
  }

  Future<bool> updateAge(int? age) async {
    if (_profile == null) return false;

    final updatedProfile = _profile!.copyWith(age: age);
    return await updateProfile(updatedProfile);
  }

  Future<bool> updateCode(String? code) async {
    if (_profile == null) return false;

    final updatedProfile = _profile!.copyWith(code: code);
    return await updateProfile(updatedProfile);
  }

  Future<bool> updateRank(int? rankId) async {
    if (_profile == null) return false;

    final updatedProfile = _profile!.copyWith(rankId: rankId);
    return await updateProfile(updatedProfile);
  }

  String? get rankImagePath {
    return _currentRank?.imgPath;
  }

  String? get rankName {
    return _currentRank?.rankName;
  }

  String? get rankShortName {
    return _currentRank?.rankNameShort;
  }
}
