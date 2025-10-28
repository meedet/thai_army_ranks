import 'package:flutter/material.dart';
import '../models/rank_model.dart';
import 'image2.dart';

class RankCard extends StatelessWidget {
  final RankModel rank;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const RankCard({
    super.key,
    required this.rank,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                height: 80,
                child: Image2(
                  path: rank.imgPath ?? '',
                  fit: BoxFit.contain,
                  errorWidget: const Icon(
                    Icons.military_tech,
                    size: 30,
                    color: Color.fromARGB(255, 255, 161, 54),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          rank.rankName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (rank.rankNameShort != null &&
                            rank.rankNameShort!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color.fromARGB(
                                255,
                                19,
                                176,
                                67,
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              rank.rankNameShort!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color.fromARGB(255, 19, 176, 67),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 4),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _getCategoryDisplayName(),
                        style: TextStyle(
                          fontSize: 11,
                          color: _getCategoryColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    if (rank.description != null &&
                        rank.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        rank.description!,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 4),
                    Text(
                      'ลำดับที่ ${rank.rankIndex}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),

              if (showActions) ...[
                const SizedBox(width: 8),
                Column(
                  children: [
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        iconSize: 20,
                        color: Color.fromARGB(255, 54, 64, 255),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete),
                        iconSize: 20,
                        color: Colors.red[600],
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getCategoryDisplayName() {
    return RankModel.categoryNames[rank.category] ?? rank.category;
  }

  Color _getCategoryColor() {
    switch (rank.category) {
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
