import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../providers/rank_provider.dart';
import '../models/profile_model.dart';
import '../models/rank_model.dart';

class EditProfileScreen extends StatefulWidget {
  static const String routeName = '/edit-profile';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _codeController = TextEditingController();

  int? _selectedRankId;
  bool _isLoading = false;
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Load ranks data if not already loaded
    await context.read<RankProvider>().loadRanks();

    // Fill form with current profile data
    final profileProvider = context.read<ProfileProvider>();
    final profile = profileProvider.profile;

    if (profile != null) {
      _nameController.text = profile.name;
      _ageController.text = profile.age?.toString() ?? '';
      _codeController.text = profile.code ?? '';
      _selectedRankId = profile.rankId;
    }

    setState(() {
      _dataLoaded = true;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'แก้ไขโปรไฟล์',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color.fromARGB(255, 19, 176, 67),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),

      body: _dataLoaded ? _buildForm() : _buildLoading(),
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 19, 176, 67).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person,
                    size: 48,
                    color: Color.fromARGB(255, 19, 176, 67),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'ข้อมูลส่วนตัว',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 19, 176, 67),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16 * 2),

            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'ชื่อ-นามสกุล *',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'กรุณากรอกชื่อ-นามสกุล';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Age field
            TextFormField(
              controller: _ageController,
              decoration: const InputDecoration(
                labelText: 'อายุ',
                prefixIcon: Icon(Icons.cake_outlined),
                border: OutlineInputBorder(),
                suffixText: 'ปี',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final age = int.tryParse(value);
                  if (age == null) {
                    return 'กรุณากรอกตัวเลขเท่านั้น';
                  }
                  if (age < 0 || age > 120) {
                    return 'กรุณากรอกอายุที่ถูกต้อง';
                  }
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Code field
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'รหัสประจำตัว',
                prefixIcon: Icon(Icons.badge_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Rank dropdown
            Consumer<RankProvider>(
              builder: (context, rankProvider, child) {
                final ranks = rankProvider.ranks;

                return DropdownButtonFormField<int?>(
                  value: _selectedRankId,
                  decoration: const InputDecoration(
                    labelText: 'ยศ',
                    prefixIcon: Icon(Icons.military_tech),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('ไม่ระบุยศ'),
                    ),
                    ...ranks.map((RankModel rank) {
                      return DropdownMenuItem<int?>(
                        value: rank.id,
                        child: Text(
                          '${rank.rankName} (${RankModel.categoryNames[rank.category] ?? rank.category})',
                        ),
                      );
                    }),
                  ],
                  onChanged: (int? value) {
                    setState(() {
                      _selectedRankId = value;
                    });
                  },
                  isExpanded: true,
                );
              },
            ),

            const SizedBox(height: 16 * 2),

            // Current rank info (if selected)
            if (_selectedRankId != null)
              Consumer<RankProvider>(
                builder: (context, rankProvider, child) {
                  final selectedRank = rankProvider.getRankById(
                    _selectedRankId!,
                  );

                  if (selectedRank != null) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(
                          selectedRank.category,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getCategoryColor(
                            selectedRank.category,
                          ).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.military_tech,
                            color: _getCategoryColor(selectedRank.category),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ยศที่เลือก: ${selectedRank.rankName}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _getCategoryColor(
                                      selectedRank.category,
                                    ),
                                  ),
                                ),
                                Text(
                                  RankModel.categoryNames[selectedRank
                                          .category] ??
                                      selectedRank.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getCategoryColor(
                                      selectedRank.category,
                                    ).withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

            const SizedBox(height: 16 * 2),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('ยกเลิก'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 19, 176, 67),
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('บันทึก'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final currentProfile = context.read<ProfileProvider>().profile;
      if (currentProfile == null) {
        throw Exception('ไม่พบข้อมูลโปรไฟล์ปัจจุบัน');
      }

      final updatedProfile = ProfileModel(
        id: currentProfile.id,
        name: _nameController.text.trim(),
        age: _ageController.text.trim().isEmpty
            ? null
            : int.tryParse(_ageController.text.trim()),
        code: _codeController.text.trim().isEmpty
            ? null
            : _codeController.text.trim(),
        rankId: _selectedRankId,
      );

      final success = await context.read<ProfileProvider>().updateProfile(
        updatedProfile,
      );

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('อัปเดตโปรไฟล์สำเร็จ'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          print('error');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('เกิดข้อผิดพลาดในการบันทึก: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'army':
        return Color.fromARGB(255, 19, 176, 67);
      case 'navy':
        return Color.fromARGB(255, 54, 64, 255);
      case 'air_force':
        return Color.fromARGB(255, 255, 161, 54);
      default:
        return Color.fromARGB(255, 19, 176, 67);
    }
  }
}
