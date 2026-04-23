import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../providers/auth_provider.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.register(
        _usernameController.text,
        _passwordController.text,
        _whatsappController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Registrasi berhasil! Silakan login.")),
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
                  "Daftar Akun Baru",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: TColors.slate900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Mulai kelola proyek video Anda di Histopel Manage.",
                  style: TextStyle(fontSize: 16, color: TColors.slate500),
                ),
                const SizedBox(height: 40),
                
                _buildInputField(
                  "Nama Pengguna",
                  _usernameController,
                  HeroIcons.user,
                  "Contoh: editor_video",
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  "No. WhatsApp",
                  _whatsappController,
                  HeroIcons.chatBubbleLeftEllipsis,
                  "Contoh: 08123456789",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  "Kata Sandi",
                  _passwordController,
                  HeroIcons.lockClosed,
                  "Minimal 6 karakter",
                  obscureText: true,
                ),
                
                const SizedBox(height: 48),
                
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.blue600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: TStyles.roundedLg),
                      elevation: 0,
                    ),
                    child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Daftar Sekarang", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, HeroIcons icon, String hint, {bool obscureText = false, TextInputType keyboardType = TextInputType.text}) {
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
            if (val == null || val.isEmpty) return "Tidak boleh kosong";
            if (obscureText && val.length < 6) return "Minimal 6 karakter";
            return null;
          },
        ),
      ],
    );
  }
}
