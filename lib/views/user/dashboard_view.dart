import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../providers/video_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard/project_card.dart';
import '../../widgets/dashboard/project_form_sheet.dart';
import '../auth/login_view.dart';
import 'profile_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const ProjectFormSheet(),
    );
  }

  Future<void> _launchWhatsApp(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse("https://wa.me/$cleanPhone");
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  void _handleLogout(BuildContext context) {
    Provider.of<AuthProvider>(context, listen: false).logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: TColors.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Halo, ${user?.username ?? 'User'}",
              style: const TextStyle(
                color: TColors.slate900,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const Text(
              "Selamat bekerja kembali!",
              style: TextStyle(
                color: TColors.slate500,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          if (user != null)
            IconButton(
              onPressed: () => _launchWhatsApp(user.whatsapp),
              tooltip: "Hubungi via WhatsApp",
              icon: const HeroIcon(
                HeroIcons.chatBubbleLeftEllipsis,
                style: HeroIconStyle.outline,
                color: TColors.emerald600,
              ),
            ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ProfileView()),
              );
            },
            tooltip: "Pengaturan Profil",
            icon: const HeroIcon(
              HeroIcons.userCircle,
              style: HeroIconStyle.outline,
              color: TColors.blue600,
            ),
          ),
          IconButton(
            onPressed: () => _handleLogout(context),
            tooltip: "Keluar Aplikasi",
            icon: const HeroIcon(
              HeroIcons.arrowRightOnRectangle,
              style: HeroIconStyle.outline,
              color: TColors.rose600,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<VideoProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Stats
                _buildSummaryCard(provider),
                const SizedBox(height: 24),
                
                const Row(
                  children: [
                    HeroIcon(
                      HeroIcons.listBullet,
                      style: HeroIconStyle.outline,
                      size: 20,
                      color: TColors.slate800,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Editting April",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: TColors.slate900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Project List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.projects.length,
                  itemBuilder: (context, index) {
                    final project = provider.projects[index];
                    return ProjectCard(
                      project: project,
                      index: index + 1,
                    );
                  },
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        backgroundColor: TColors.blue600,
        child: const HeroIcon(
          HeroIcons.plus,
          style: HeroIconStyle.outline,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(VideoProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [TColors.blue600, TColors.blue700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: TStyles.rounded2xl,
        boxShadow: [
          BoxShadow(
            color: TColors.blue500.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Pendapatan",
            style: TextStyle(
              color: TColors.blue100,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            provider.formattedTotalAmount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat(
                HeroIcons.checkCircle,
                "${provider.projects.length} Video",
              ),
              const SizedBox(width: 20),
              _buildMiniStat(
                HeroIcons.clock,
                "Bulan April",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(HeroIcons icon, String text) {
    return Row(
      children: [
        HeroIcon(
          icon,
          style: HeroIconStyle.solid,
          size: 16,
          color: TColors.blue200,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
