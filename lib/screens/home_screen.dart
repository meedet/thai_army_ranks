import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_section.dart';
import '../widgets/image2.dart';
import '../models/rank_model.dart';
import 'rank_list_screen.dart';
import 'edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: Image2(path: 'assets/images/logo.png'),
            ),
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: ProfileSection(
                  onEditPressed: () {
                    Navigator.pushNamed(context, EditProfileScreen.routeName);
                  },
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'เลือกประเภททหาร',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 19, 176, 67),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Column(
                    children: [
                      _buildMilitaryBranchButton(
                        context: context,
                        category: 'army',
                        title: RankModel.categoryNames['army']!,
                        color: Color.fromARGB(255, 19, 176, 67),
                      ),

                      const SizedBox(height: 8),

                      _buildMilitaryBranchButton(
                        context: context,
                        category: 'navy',
                        title: RankModel.categoryNames['navy']!,
                        color: Color.fromARGB(255, 54, 64, 255),
                      ),

                      const SizedBox(height: 8),

                      _buildMilitaryBranchButton(
                        context: context,
                        category: 'air_force',
                        title: RankModel.categoryNames['air_force']!,
                        color: Color.fromARGB(255, 255, 161, 54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMilitaryBranchButton({
    required BuildContext context,
    required String category,
    required String title,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              RankListScreen.routeName,
              arguments: category,
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.2),
                  ),
                  child: Icon(
                      _getDefaultIcon(category),
                      size: 30,
                      color: color,
                    ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                Icon(Icons.arrow_forward_ios, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getDefaultIcon(String category) {
    switch (category) {
      case 'army':
        return Icons.security;
      case 'navy':
        return Icons.sailing;
      case 'air_force':
        return Icons.flight;
      default:
        return Icons.military_tech;
    }
  }
}
