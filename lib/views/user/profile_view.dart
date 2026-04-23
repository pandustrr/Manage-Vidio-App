import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/video_provider.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _whatsappController;
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    _usernameController = TextEditingController(text: user?.username);
    _whatsappController = TextEditingController(text: user?.whatsapp);
  }

  void _handleUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final videoProvider = Provider.of<VideoProvider>(context, listen: false);
      final oldUsername = auth.currentUser?.username ?? '';
      final newUsername = _usernameController.text;

      final success = await auth.updateProfile(
        newUsername: newUsername,
        newWhatsapp: _whatsappController.text,
        newPassword: _passwordController.text.isNotEmpty ? _passwordController.text : null,
      );

      if (success) {
        // Migrate projects if username changed
        if (newUsername != oldUsername) {
          await videoProvider.migrateOwnerId(oldUsername, newUsername);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profil berhasil diperbarui!")),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Username sudah digunakan!")),
          );
        }
      }
      
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const HeroIcon(HeroIcons.chevronLeft, color: TColors.slate900),
        ),
        title: const Text(
          "Pengaturan Profil",
          style: TextStyle(color: TColors.slate900, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ubah Informasi Akun",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: TColors.slate900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Perbarui username, nomor WhatsApp, atau kata sandi Anda.",
                  style: TextStyle(fontSize: 14, color: TColors.slate500),
                ),
                const SizedBox(height: 32),
                
                _buildInputField(
                  "Nama Pengguna",
                  _usernameController,
                  HeroIcons.user,
                  "Username anda",
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  "No. WhatsApp",
                  _whatsappController,
                  HeroIcons.chatBubbleLeftEllipsis,
                  "Nomor WhatsApp",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  "Kata Sandi Baru",
                  _passwordController,
                  HeroIcons.lockClosed,
                  "Kosongkan jika tidak ingin diubah",
                  obscureText: true,
                  required: false,
                ),
                
                const SizedBox(height: 40),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.blue600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: TStyles.roundedLg),
                      elevation: 0,
                    ),
                    child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Simpan Perubahan", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, HeroIcons icon, String hint, {bool obscureText = false, TextInputType keyboardType = TextInputType.text, bool required = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: TColors.slate700)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: TColors.slate300, fontSize: 14),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: HeroIcon(icon, style: HeroIconStyle.outline, size: 20, color: TColors.slate400),
            ),
            filled: true,
            fillColor: TColors.slate50,
            enabledBorder: OutlineInputBorder(borderRadius: TStyles.roundedLg, borderSide: const BorderSide(color: TColors.slate200)),
            focusedBorder: OutlineInputBorder(borderRadius: TStyles.roundedLg, borderSide: const BorderSide(color: TColors.blue600, width: 2)),
          ),
          validator: (val) {
            if (required && (val == null || val.isEmpty)) return "Tidak boleh kosong";
            if (obscureText && val != null && val.isNotEmpty && val.length < 6) return "Minimal 6 karakter";
            return null;
          },
        ),
      ],
    );
  }
}
