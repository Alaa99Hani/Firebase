import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProjectCard extends StatelessWidget {
  final String title;
  final String description;
  final int teamCount;
  final DateTime startDate;
  final DateTime deadline;
  final VoidCallback? onTap;

  const ProjectCard({
    super.key,
    required this.title,
    required this.description,
    required this.teamCount,
    required this.startDate,
    required this.deadline,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0.8,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              // Description
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),

              // Info row (team, date)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Team count
                  Row(
                    children: [
                      const Icon(Icons.group_outlined,
                          color: Colors.indigo, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        "$teamCount Members",
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),

                  // Dates
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          color: Colors.indigo[400], size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "${dateFormat.format(startDate)} → ${dateFormat.format(deadline)}",
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
