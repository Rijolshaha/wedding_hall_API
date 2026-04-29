import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  final String? preSelectedRole;

  const RegisterScreen({super.key, this.preSelectedRole});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _password2Controller = TextEditingController();
  bool _obscurePassword = true;
  bool _obscurePassword2 = true;
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.preSelectedRole ?? 'user';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              username: _usernameController.text.trim(),
              email: _emailController.text.trim(),
              firstName: _firstNameController.text.trim(),
              lastName: _lastNameController.text.trim(),
              password: _passwordController.text,
              password2: _password2Controller.text,
              role: _selectedRole,
            ),
          );
    }
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'owner':
        return "To'yxona Egasi";
      case 'admin':
        return 'Administrator';
      default:
        return 'Foydalanuvchi';
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'owner':
        return Icons.business_rounded;
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: AppTextStyles.body2.copyWith(color: Colors.white),
                ),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          } else if (state is AuthAuthenticated) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Stack(
            children: [
              // Gradient header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 240,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryDark,
                        AppColors.primary,
                        AppColors.primaryLight
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Decorative circles
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 30,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withValues(alpha: 0.15),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    // Back button + header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 24, 0),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_ios_rounded,
                                color: Colors.white),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Ro'yxatdan o'tish",
                                  style: AppTextStyles.headline4
                                      .copyWith(color: Colors.white),
                                ).animate(delay: 100.ms).fade(duration: 300.ms),
                                Text(
                                  'Yangi hisob yarating',
                                  style: AppTextStyles.body3
                                      .copyWith(color: Colors.white70),
                                ).animate(delay: 150.ms).fade(duration: 300.ms),
                              ],
                            ),
                          ),
                          // Role badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_roleIcon(_selectedRole),
                                    size: 14, color: Colors.white),
                                const SizedBox(width: 6),
                                Text(
                                  _roleLabel(_selectedRole),
                                  style: AppTextStyles.caption
                                      .copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ).animate(delay: 200.ms).fade(duration: 300.ms),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Form card
                    Expanded(
                      child: SingleChildScrollView(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: AppColors.shadow3,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Personal info section
                                _buildSectionTitle('Shaxsiy ma\'lumotlar',
                                        Icons.person_outline_rounded)
                                    .animate(delay: 200.ms)
                                    .fade(duration: 300.ms),

                                const SizedBox(height: 16),

                                // First + Last name row
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _firstNameController,
                                        label: 'Ism',
                                        icon: Icons.badge_rounded,
                                        enabled: !isLoading,
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'Ismingizni kiriting'
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _lastNameController,
                                        label: 'Familiya',
                                        icon: Icons.badge_outlined,
                                        enabled: !isLoading,
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'Familiyangizni kiriting'
                                                : null,
                                      ),
                                    ),
                                  ],
                                )
                                    .animate(delay: 250.ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.05),

                                const SizedBox(height: 12),

                                _buildTextField(
                                  controller: _usernameController,
                                  label: 'Foydalanuvchi nomi',
                                  icon: Icons.alternate_email_rounded,
                                  enabled: !isLoading,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Foydalanuvchi nomini kiriting';
                                    }
                                    if (v.trim().length < 3) {
                                      return 'Kamida 3 ta belgi';
                                    }
                                    return null;
                                  },
                                )
                                    .animate(delay: 300.ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.05),

                                const SizedBox(height: 12),

                                _buildTextField(
                                  controller: _emailController,
                                  label: 'Email',
                                  icon: Icons.email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  enabled: !isLoading,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Email kiriting';
                                    }
                                    if (!v.contains('@')) {
                                      return "To'g'ri email kiriting";
                                    }
                                    return null;
                                  },
                                )
                                    .animate(delay: 350.ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.05),

                                const SizedBox(height: 20),

                                // Role section
                                _buildSectionTitle('Rol tanlang',
                                        Icons.manage_accounts_rounded)
                                    .animate(delay: 400.ms)
                                    .fade(duration: 300.ms),

                                const SizedBox(height: 12),

                                _buildRoleSelector(isLoading)
                                    .animate(delay: 420.ms)
                                    .fade(duration: 300.ms),

                                const SizedBox(height: 20),

                                // Password section
                                _buildSectionTitle(
                                        'Parol', Icons.lock_outline_rounded)
                                    .animate(delay: 450.ms)
                                    .fade(duration: 300.ms),

                                const SizedBox(height: 12),

                                _buildTextField(
                                  controller: _passwordController,
                                  label: 'Parol',
                                  icon: Icons.lock_rounded,
                                  obscureText: _obscurePassword,
                                  enabled: !isLoading,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: AppColors.textHint,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() =>
                                        _obscurePassword = !_obscurePassword),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Parolni kiriting';
                                    }
                                    if (v.length < 6) {
                                      return 'Kamida 6 ta belgi';
                                    }
                                    return null;
                                  },
                                )
                                    .animate(delay: 480.ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.05),

                                const SizedBox(height: 12),

                                _buildTextField(
                                  controller: _password2Controller,
                                  label: 'Parolni tasdiqlang',
                                  icon: Icons.lock_outline_rounded,
                                  obscureText: _obscurePassword2,
                                  enabled: !isLoading,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword2
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: AppColors.textHint,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() =>
                                        _obscurePassword2 = !_obscurePassword2),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Parolni tasdiqlang';
                                    }
                                    if (v != _passwordController.text) {
                                      return 'Parollar mos kelmaydi';
                                    }
                                    return null;
                                  },
                                )
                                    .animate(delay: 510.ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.05),

                                const SizedBox(height: 28),

                                // Register button
                                ElevatedButton(
                                  onPressed: isLoading ? null : _handleRegister,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        AppColors.primaryTint2,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : Text("Ro'yxatdan o'tish",
                                          style: AppTextStyles.button),
                                )
                                    .animate(delay: 550.ms)
                                    .fade(duration: 300.ms)
                                    .slideY(begin: 0.2),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: 150.ms)
                            .fade(duration: 400.ms)
                            .slideY(begin: 0.1),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Text(title, style: AppTextStyles.label.copyWith(fontSize: 14)),
        const SizedBox(width: 10),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }

  Widget _buildRoleSelector(bool isLoading) {
    final roles = [
      {
        'value': 'user',
        'label': 'Foydalanuvchi',
        'desc': "Ko'rish va bron qilish",
        'icon': Icons.person_rounded
      },
      {
        'value': 'owner',
        'label': "To'yxona Egasi",
        'desc': 'Boshqarish va bronlar',
        'icon': Icons.business_rounded
      },
      {
        'value': 'admin',
        'label': 'Administrator',
        'desc': "To'liq boshqarish",
        'icon': Icons.admin_panel_settings_rounded
      },
    ];

    return Row(
      children: roles.map((role) {
        final isSelected = _selectedRole == role['value'];
        return Expanded(
          child: GestureDetector(
            onTap: isLoading
                ? null
                : () => setState(() => _selectedRole = role['value'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: role['value'] != 'admin' ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? AppColors.primaryTint : AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    role['icon'] as IconData,
                    size: 22,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    role['label'] as String,
                    style: AppTextStyles.caption.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    bool enabled = true,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextStyles.body2,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
