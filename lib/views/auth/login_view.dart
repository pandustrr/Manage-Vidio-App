import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import '../../core/theme/tailwind_colors.dart';
import '../../core/theme/tailwind_styles.dart';
import '../../providers/auth_provider.dart';
import '../user/dashboard_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.login(
        _usernameController.text,
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardView()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Username atau password salah!")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: TColors.blue50,
                    borderRadius: TStyles.roundedXl,
                  ),
                  child: const HeroIcon(
                    HeroIcons.videoCamera,
                    style: HeroIconStyle.solid,
                    size: 24,
                    color: TColors.blue600,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Selamat Datang",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: TColors.slate900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Kelola proyek video Anda dengan rapi dan terukur.",
                  style: TextStyle(
                    fontSize: 14,
                    color: TColors.slate500,
                  ),
                ),
                const SizedBox(height: 48),
                
                
                const SizedBox(height: 32),
                
                // Input Fields
                _buildInputField(
                  "Nama Pengguna",
                  _usernameController,
                  HeroIcons.user,
                  "Masukkan nama anda",
                ),
                const SizedBox(height: 20),
                _buildInputField(
                  "Kata Sandi",
                  _passwordController,
                  HeroIcons.lockClosed,
                  "••••••••",
                  obscureText: true,
                ),
                
                const SizedBox(height: 40),
                
                // Login Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.blue600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: TStyles.roundedLg,
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text(
                          "Login Sekarang",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Register Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: TColors.slate50,
                    borderRadius: TStyles.roundedXl,
                    border: Border.all(color: TColors.slate200),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Belum Terdaftar?",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: TColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Daftar akun baru untuk mulai mengelola proyek Anda.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: TColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RegisterView()),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: TColors.blue600),
                            shape: RoundedRectangleBorder(
                              borderRadius: TStyles.roundedLg,
                            ),
                          ),
                          child: const Text(
                            "Buat Akun Baru",
                            style: TextStyle(
                              color: TColors.blue600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildInputField(String label, TextEditingController controller, HeroIcons icon, String hint, {bool obscureText = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: TColors.slate700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: TColors.slate300),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: HeroIcon(
                icon,
                style: HeroIconStyle.outline,
                size: 20,
                color: TColors.slate400,
              ),
            ),
            filled: true,
            fillColor: TColors.slate50,
            enabledBorder: OutlineInputBorder(
              borderRadius: TStyles.roundedLg,
              borderSide: const BorderSide(color: TColors.slate200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: TStyles.roundedLg,
              borderSide: const BorderSide(color: TColors.blue600, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: TStyles.roundedLg,
              borderSide: const BorderSide(color: TColors.rose500),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: TStyles.roundedLg,
              borderSide: const BorderSide(color: TColors.rose600, width: 2),
            ),
          ),
          validator: (val) {
            if (val == null || val.isEmpty) {
              return "Kolom ini wajib diisi";
            }
            return null;
          },
        ),
      ],
    );
  }
}
