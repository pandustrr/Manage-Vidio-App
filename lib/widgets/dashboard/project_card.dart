import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../models/video_project.dart';
import '../../providers/video_provider.dart';
import '../../providers/auth_provider.dart';
import 'project_form_sheet.dart';

class ProjectCard extends StatelessWidget {
  final VideoProject project;
  final int index;

  const ProjectCard({
    super.key,
    required this.project,
    required this.index,
  });

  void _showEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ProjectFormSheet(project: project),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Proyek", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: Text("Apakah Anda yakin ingin menghapus '${project.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: TColors.slate500)),
          ),
          TextButton(
            onPressed: () {
              Provider.of<VideoProvider>(context, listen: false).deleteProject(project.id);
              Navigator.pop(context);
            },
            child: const Text("Hapus", style: TextStyle(color: TColors.rose600, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final bool isAdmin = auth.currentUser?.role == 'admin';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: TStyles.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Index and Title
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: TColors.slate50,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: TColors.blue100,
                    borderRadius: TStyles.roundedMd,
                  ),
                  child: Text(
                    "$index",
                    style: const TextStyle(
                      color: TColors.blue700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: TColors.slate800,
                        ),
                      ),
                      if (isAdmin)
                        Text(
                          "Editor: ${project.ownerId}",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: TColors.blue600,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  project.formattedTotalPrice,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: TColors.emerald600,
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const HeroIcon(HeroIcons.ellipsisVertical, size: 20, color: TColors.slate400),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditSheet(context);
                    } else if (value == 'delete') {
                      _showDeleteDialog(context);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          HeroIcon(HeroIcons.pencil, size: 16, color: TColors.blue600),
                          SizedBox(width: 8),
                          Text("Edit", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          HeroIcon(HeroIcons.trash, size: 16, color: TColors.rose600),
                          SizedBox(width: 8),
                          Text("Hapus", style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildInfoRow(
                  HeroIcons.documentText,
                  "Script Dikirim",
                  "${project.scriptSentDay}, ${project.scriptSentDate}",
                  TColors.indigo600,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  HeroIcons.videoCamera,
                  "Video Selesai",
                  "${project.videoDoneDay}, ${project.videoDoneDate} ${project.videoDoneTime}",
                  TColors.rose600,
                ),
                const Divider(height: 24, color: TColors.slate100),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Tarif: ${project.formattedRate}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: TColors.slate500,
                      ),
                    ),
                    Text(
                      "Menit: ${project.quantity}",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: TColors.slate700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(HeroIcons icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        HeroIcon(
          icon,
          style: HeroIconStyle.outline,
          size: 16,
          color: iconColor,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: TColors.slate400,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: TColors.slate700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
