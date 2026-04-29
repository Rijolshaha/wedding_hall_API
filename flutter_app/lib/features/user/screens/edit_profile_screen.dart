import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthRepository _authRepository = AuthRepository();
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _fullNameController =
          TextEditingController(text: authState.user.fullName);
      _emailController =
          TextEditingController(text: authState.user.email ?? '');
      _phoneController = TextEditingController(text: '');
    } else {
      _fullNameController = TextEditingController();
      _emailController = TextEditingController();
      _phoneController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Profilni tahrirlash'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  // Avatar with edit button
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: AppColors.shadow2,
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person_rounded,
                            size: 50,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 12),
                  Text(
                    'Rasmni o\'zgartirish',
                    style: AppTextStyles.body3.copyWith(color: Colors.white70),
                  ).animate(delay: 100.ms).fade(duration: 300.ms),
                ],
              ),
            ),

            // Form
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Shaxsiy ma\'lumotlar', style: AppTextStyles.headline4)
                        .animate(delay: 150.ms)
                        .fade(duration: 300.ms),
                    const SizedBox(height: 20),

                    // Full name
                    AppTextField(
                      label: 'To\'liq ism',
                      hint: 'Ismingizni kiriting',
                      icon: Icons.person_rounded,
                      controller: _fullNameController,
                    )
                        .animate(delay: 200.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Email
                    AppTextField(
                      label: 'Email',
                      hint: 'email@example.com',
                      icon: Icons.email_rounded,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    )
                        .animate(delay: 250.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Phone
                    AppTextField(
                      label: 'Telefon raqam',
                      hint: '+998 XX XXX XX XX',
                      icon: Icons.phone_rounded,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    )
                        .animate(delay: 300.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 32),

                    // Save button
                    AppButton(
                      text: _isSaving ? 'Saqlanmoqda...' : 'Saqlash',
                      loading: _isSaving,
                      onTap: _isSaving ? null : _saveProfile,
                    )
                        .animate(delay: 350.ms)
                        .fade(duration: 300.ms)
                        .scale(begin: const Offset(0.9, 0.9)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await _authRepository.updateProfile(
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Profil muvaffaqiyatli yangilandi'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Saqlashda xato: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
