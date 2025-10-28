import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rank_provider.dart';
import '../models/rank_model.dart';
import '../widgets/rank_card.dart';
import 'add_edit_rank_screen.dart';

class RankListScreen extends StatefulWidget {
  static const String routeName = '/rank-list';

  const RankListScreen({super.key});

  @override
  State<RankListScreen> createState() => _RankListScreenState();
}

class _RankListScreenState extends State<RankListScreen> {
  String? category;
  bool sortAscending = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      category = args;
    }

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          category != null
              ? 'ยศ${RankModel.categoryNames[category] ?? category}'
              : 'ยศทหาร',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _getCategoryColor(),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),

      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Color.fromARGB(255, 245, 245, 245),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'เรียงลำดับ:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<bool>(
                      value: sortAscending,
                      onChanged: (bool? value) {
                        if (value != null) {
                          setState(() {
                            sortAscending = value;
                          });
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: true, child: Text('สูงไปต่ำ')),
                        DropdownMenuItem(value: false, child: Text('ต่ำไปสูง')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Consumer<RankProvider>(
              builder: (context, rankProvider, child) {
               
                List<RankModel> ranks = category != null
                    ? rankProvider.getRanksByCategorySorted(
                        category!,
                        ascending: sortAscending,
                      )
                    : rankProvider.ranks;

                if (ranks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.military_tech_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          category != null
                              ? 'ยังไม่มียศ${RankModel.categoryNames[category] ?? category}'
                              : 'ยังไม่มีข้อมูลยศ',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: ranks.length,
                  itemBuilder: (context, index) {
                    final rank = ranks[index];
                    return RankCard(
                      rank: rank,
                      onEdit: () => _editRank(rank),
                      onDelete: () => _deleteRank(rank),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addRank,
        backgroundColor: _getCategoryColor(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Color _getCategoryColor() {
    if (category == null) return Color.fromARGB(255, 19, 176, 67);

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

  void _addRank() {
    Navigator.pushNamed(
      context,
      AddEditRankScreen.routeName,
      arguments: {'isEdit': false, 'category': category},
    );
  }

  void _editRank(RankModel rank) {
    Navigator.pushNamed(
      context,
      AddEditRankScreen.routeName,
      arguments: {'isEdit': true, 'rank': rank, 'category': category},
    );
  }

  void _deleteRank(RankModel rank) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ยืนยันการลบ'),
          content: Text('คุณต้องการลบยศ "${rank.rankName}" หรือไม่?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();

                final success = await context.read<RankProvider>().deleteRank(
                  rank.id!,
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'ลบยศ "${rank.rankName}" สำเร็จ'
                            : 'เกิดข้อผิดพลาดในการลบยศ',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('ลบ'),
            ),
          ],
        );
      },
    );
  }
}
