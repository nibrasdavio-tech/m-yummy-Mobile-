import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';

import '../../../../shared/widgets/buttons/custom_back_button.dart';
import '../../../../shared/widgets/buttons/custom_button.dart';
import '../../../../shared/widgets/fields/custom_text_field.dart';
import '../../../../shared/widgets/auth/auth_footer.dart';
import '../../../../shared/widgets/auth/auth_header.dart';

import './register_screen.dart';
import '../../../../main.dart';
import '../../../admin/auth/screens/admin_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();

    super.dispose();
  }
  void _handleLogin() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulasi proses login Customer
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login berhasil!'),
          backgroundColor: Colors.green,
        ),
      );

      // Masuk ke halaman Customer
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const HomePage(),
        ),
      );
    });
  }

  void _navigateToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  void _navigateToAdmin() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AdminLoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.screenHorizontalPadding,
          ),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: AppSizes.paddingMD,
                ),

                const CustomBackButton(),

                const SizedBox(
                  height: AppSizes.paddingXXL,
                ),

                const AuthHeader(
                  title: 'Selamat Datang',
                  subtitle: 'Masuk untuk melanjutkan',
                ),

                const SizedBox(
                  height: AppSizes.paddingXL,
                ),

                CustomTextField(
                  hintText: 'No.HP',
                  prefixIcon: Icons.phone_outlined,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,

                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nomor HP wajib diisi';
                    }

                    if (value.trim().length < 10) {
                      return 'Nomor HP minimal 10 digit';
                    }

                    return null;
                  },
                ),

                const SizedBox(
                  height: AppSizes.inputSpacing,
                ),

                CustomTextField(
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  controller: _passwordController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Password wajib diisi';
                    }

                    if (value.length < 6) {
                      return 'Password minimal 6 karakter';
                    }

                    return null;
                  },
                ),

                const SizedBox(
                  height: AppSizes.formToButtonSpacing,
                ),

                CustomButton(
                  text: 'Masuk',
                  onPressed: _handleLogin,
                  isLoading: _isLoading,
                ),

                const SizedBox(
                  height: AppSizes.buttonToFooterSpacing,
                ),

                AuthFooter(
                  questionText: 'Belum punya akun? ',
                  actionText: 'Daftar',
                  onActionTap: _navigateToRegister,
                ),

                const SizedBox(
                  height: AppSizes.paddingXL,
                ),

                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: Colors.grey.shade300,
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      child: Text(
                        'atau',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    Expanded(
                      child: Divider(
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 16,
                ),

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: OutlinedButton.icon(
                    onPressed: _navigateToAdmin,

                    icon: const Icon(
                      Icons.admin_panel_settings_outlined,
                    ),

                    label: const Text(
                      'Masuk sebagai Admin',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,

                      side: BorderSide(
                        color: AppColors.primaryBlue,
                        width: 1.5,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}