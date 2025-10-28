import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/rank_provider.dart';
import '../models/rank_model.dart';
import '../widgets/image2.dart';

class AddEditRankScreen extends StatefulWidget {
  static const String routeName = '/add-edit-rank';

  const AddEditRankScreen({super.key});

  @override
  State<AddEditRankScreen> createState() => _AddEditRankScreenState();
}

class _AddEditRankScreenState extends State<AddEditRankScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rankNameController = TextEditingController();
  final _rankNameShortController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _rankIndexController = TextEditingController();

  String _selectedCategory = 'army';
  String? _imagePath;
  File? _selectedImageFile;

  bool _isEdit = false;
  RankModel? _editingRank;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _isEdit = args['isEdit'] ?? false;
      _editingRank = args['rank'];

      if (args['category'] != null) {
        _selectedCategory = args['category'];
      }

      if (_isEdit && _editingRank != null) {
        _fillFormWithRankData();
      }
    }
  }

  void _fillFormWithRankData() {
    final rank = _editingRank!;
    _rankNameController.text = rank.rankName;
    _rankNameShortController.text = rank.rankNameShort ?? '';
    _descriptionController.text = rank.description ?? '';
    _rankIndexController.text = rank.rankIndex.toString();
    _selectedCategory = rank.category;
    _imagePath = rank.imgPath;
  }

  @override
  void dispose() {
    _rankNameController.dispose();
    _rankNameShortController.dispose();
    _descriptionController.dispose();
    _rankIndexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'แก้ไขยศ' : 'เพิ่มยศใหม่',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _getCategoryColor(),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _rankNameController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อยศ *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกชื่อยศ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _rankNameShortController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อย่อ',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'ประเภททหาร *',
                  border: OutlineInputBorder(),
                ),
                items: RankModel.categoryNames.entries.map((entry) {
                  return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาเลือกประเภททหาร';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'คำอธิบาย',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _rankIndexController,
                decoration: const InputDecoration(
                  labelText: 'ลำดับยศ *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'กรุณากรอกลำดับยศ';
                  }
                  if (int.tryParse(value) == null) {
                    return 'กรุณากรอกตัวเลขเท่านั้น';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'รูปยศ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                          color: Color.fromARGB(255, 245, 245, 245),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildImagePreview(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('เลือกจากแกลเลอรี่'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('ถ่ายรูป'),
                          ),
                        ),
                      ],
                    ),

                    if (_selectedImageFile != null ||
                        (_imagePath != null && _imagePath!.isNotEmpty))
                      Center(
                        child: TextButton.icon(
                          onPressed: _removeImage,
                          icon: const Icon(Icons.remove_circle_outline),
                          label: const Text('ลบรูป'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16 * 2),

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
                      onPressed: _isLoading ? null : _saveRank,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getCategoryColor(),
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
                          : Text(_isEdit ? 'บันทึก' : 'เพิ่ม'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImageFile != null) {
      return Image.file(
        _selectedImageFile!,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
      );
    } else if (_imagePath != null && _imagePath!.isNotEmpty) {
      return Image2(
        path: _imagePath!,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
      );
    } else {
      return const Icon(
        Icons.military_tech,
        size: 48,
        color: Color.fromARGB(255, 255, 161, 54),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImageFile = File(image.path);
          _imagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('เกิดข้อผิดพลาดในการเลือกรูป: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageFile = null;
      _imagePath = null;
    });
  }

  Future<void> _saveRank() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final rank = RankModel(
        id: _isEdit ? _editingRank!.id : null,
        category: _selectedCategory,
        rankName: _rankNameController.text.trim(),
        rankNameShort: _rankNameShortController.text.trim().isEmpty
            ? null
            : _rankNameShortController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        imgPath: _imagePath,
        rankIndex: int.parse(_rankIndexController.text.trim()),
      );

      bool success;
      if (_isEdit) {
        success = await context.read<RankProvider>().updateRank(rank);
      } else {
        success = await context.read<RankProvider>().addRank(rank);
      }

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEdit
                    ? 'แก้ไขยศ "${rank.rankName}" สำเร็จ'
                    : 'เพิ่มยศ "${rank.rankName}" สำเร็จ',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          print('error');
        }
      }
    } catch (e) {
      print('เกิดข้อผิดพลาดในการบันทึก: $e');
    }
  }

  Color _getCategoryColor() {
    switch (_selectedCategory) {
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
