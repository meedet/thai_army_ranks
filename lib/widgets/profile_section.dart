import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
// import '../helpers/constants.dart';
import '../models/rank_model.dart';
import 'image2.dart';

class ProfileSection extends StatelessWidget {
  final VoidCallback? onEditPressed;

  const ProfileSection({super.key, this.onEditPressed});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        final profile = profileProvider.profile;

        if (profile == null) {
          return const Center(
            child: Text(
              'ไม่พบข้อมูลโปรไฟล์',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return Container(
          width: double.infinity,
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 241, 241, 241),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(
                  255,
                  223,
                  223,
                  223,
                ).withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // รูปแบบเต็ม height
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image2(
                        path: 'assets/images/mascot.png',
                        fit: BoxFit.cover,
                        errorWidget: const Icon(
                          Icons.person,
                          size: 60,
                          color: Color.fromARGB(255, 19, 176, 67),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (profileProvider.currentRank?.rankNameShort != null)
                          Text(
                            '${profileProvider.currentRank!.rankNameShort}',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 19, 176, 67),
                            ),
                          ),
                        Text(
                          profile.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 19, 176, 67),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        if (profileProvider.currentRank != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 240, 240, 240),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getCategoryDisplayName(
                                profileProvider.currentRank!.category,
                              ),
                              style: TextStyle(
                                fontSize: 18,
                                color: _getCategoryColor(
                                  profileProvider.currentRank!.category,
                                ),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                        const SizedBox(height: 12),

                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (profileProvider.rankImagePath != null &&
                                  profileProvider.rankImagePath!.isNotEmpty)
                                Container(
                                  width: 70,
                                  height: 140,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image2(
                                      path: profileProvider.rankImagePath!,
                                      fit: BoxFit.contain,
                                      errorWidget: const Icon(
                                        Icons.military_tech,
                                        size: 25,
                                        color: Color.fromARGB(255,255,161,54,),
                                      ),
                                    ),
                                  ),
                                ),

                              const SizedBox(width: 12),

                              // Column แสดงข้อมูลอื่น ๆ
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text ยศอะไร
                                    if (profileProvider.currentRank != null)
                                      Text(
                                        'ยศ : ${profileProvider.currentRank!.rankName}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                    const SizedBox(height: 4),

                                    // Text อายุ
                                    if (profile.age != null)
                                      Text(
                                        'อายุ : ${profile.age} ปี',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                    const SizedBox(height: 4),

                                    // Text รหัส
                                    if (profile.code != null &&
                                        profile.code!.isNotEmpty)
                                      Text(
                                        'รหัส : ${profile.code}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (onEditPressed != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    onPressed: onEditPressed,
                    icon: const Icon(Icons.edit),
                    color: Color.fromARGB(255, 54, 64, 255),
                    iconSize: 24,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _getCategoryDisplayName(String category) {
    return RankModel.categoryNames[category] ?? category;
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
        return Colors.grey;
    }
  }
}
