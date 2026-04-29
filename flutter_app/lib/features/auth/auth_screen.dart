import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/models.dart';
import 'cubit/auth_cubit.dart';

class AuthScreen extends StatefulWidget {
  final String role;
  const AuthScreen({super.key, required this.role});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int _tab = 0;

  final _loginUser = TextEditingController();
  final _loginPass = TextEditingController();

  final _regUser = TextEditingController();
  final _regFirst = TextEditingController();
  final _regLast = TextEditingController();
  final _regPass = TextEditingController();
  final _regPass2 = TextEditingController();

  String? _userErr, _passErr, _pass2Err;

  @override
  void dispose() {
    _loginUser.dispose();
    _loginPass.dispose();
    _regUser.dispose();
    _regFirst.dispose();
    _regLast.dispose();
    _regPass.dispose();
    _regPass2.dispose();
    super.dispose();
  }

  void _login(BuildContext ctx) {
    setState(() {
      _userErr =
          _loginUser.text.trim().length < 3 ? 'Kamida 3 belgi kiriting' : null;
      _passErr =
          _loginPass.text.trim().length < 6 ? 'Kamida 6 belgi kiriting' : null;
    });
    if (_userErr != null || _passErr != null) return;
    ctx.read<AuthCubit>().login(
          username: _loginUser.text.trim(),
          password: _loginPass.text.trim(),
        );
  }

  void _register(BuildContext ctx) {
    setState(() {
      _userErr = _regUser.text.trim().length < 3 ? 'Kamida 3 belgi' : null;
      _passErr = _regPass.text.trim().length < 6 ? 'Kamida 6 belgi' : null;
      _pass2Err = _regPass.text != _regPass2.text ? 'Parollar mos emas' : null;
    });
    if (_userErr != null || _passErr != null || _pass2Err != null) return;
    ctx.read<AuthCubit>().register(
          username: _regUser.text.trim(),
          password: _regPass.text.trim(),
          password2: _regPass2.text.trim(),
          email: '',
          firstName: _regFirst.text.trim(),
          lastName: _regLast.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (ctx, state) {
        if (state is AuthSuccess) {
          final role = state.user.role.value;
          ctx.go(role == 'admin' || role == 'owner' ? '/admin' : '/user');
        }
        if (state is AuthError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
          ctx.read<AuthCubit>().resetError();
        }
      },
      builder: (ctx, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(children: [
            // bg decoration
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -40,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withValues(alpha: 0.04),
                ),
              ),
            ),
            SafeArea(
              child: Column(children: [
                // ── Top bar ──────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(children: [
                    // Back button
                    GestureDetector(
                      onTap: () => context.go('/role'),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: AppColors.shadow1,
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: AppColors.textPrimary, size: 20),
                      ),
                    ),
                    const Spacer(),
                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.primaryTint2),
                      ),
                      child: Row(children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.role == 'admin'
                              ? 'Administrator sifatida'
                              : 'Foydalanuvchi sifatida',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ),

                // ── Content ──────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(children: [
                      const SizedBox(height: 20),

                      // Headline
                      AnimatedSwitcher(
                        duration: 300.ms,
                        child: Align(
                          key: ValueKey(_tab),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _tab == 0 ? 'Xush kelibsiz!' : 'Hisob yarating',
                            style: AppTextStyles.headline2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: 300.ms,
                        child: Align(
                          key: ValueKey('sub$_tab'),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _tab == 0
                                ? 'Hisobingizga kiring'
                                : 'Yangi hisob ochish',
                            style: AppTextStyles.body3,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Tab bar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(children: [
                          _TabBtn(
                            label: 'Kirish',
                            selected: _tab == 0,
                            onTap: () => setState(() => _tab = 0),
                          ),
                          _TabBtn(
                            label: "Ro'yxatdan o'tish",
                            selected: _tab == 1,
                            onTap: () => setState(() => _tab = 1),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 28),

                      // Form
                      AnimatedSwitcher(
                        duration: 300.ms,
                        transitionBuilder: (child, anim) =>
                            FadeTransition(opacity: anim, child: child),
                        child: _tab == 0
                            ? _LoginForm(
                                key: const ValueKey('login'),
                                userCtrl: _loginUser,
                                passCtrl: _loginPass,
                                userErr: _userErr,
                                passErr: _passErr,
                                loading: loading,
                                onChanged: () => setState(() {}),
                                onSubmit: () => _login(ctx),
                              )
                            : _RegisterForm(
                                key: const ValueKey('register'),
                                userCtrl: _regUser,
                                firstCtrl: _regFirst,
                                lastCtrl: _regLast,
                                passCtrl: _regPass,
                                pass2Ctrl: _regPass2,
                                userErr: _userErr,
                                passErr: _passErr,
                                pass2Err: _pass2Err,
                                loading: loading,
                                onChanged: () => setState(() {}),
                                onSubmit: () => _register(ctx),
                              ),
                      ),

                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ]),
            ),
          ]),
        );
      },
    );
  }
}

// ── Tab Button ─────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabBtn(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected ? AppColors.shadow1 : null,
          ),
          child: Text(
            label,
            style: selected
                ? AppTextStyles.tabSelected
                : AppTextStyles.tabUnselected,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// ── Login Form ─────────────────────────────────
class _LoginForm extends StatelessWidget {
  final TextEditingController userCtrl, passCtrl;
  final String? userErr, passErr;
  final bool loading;
  final VoidCallback onChanged, onSubmit;

  const _LoginForm({
    super.key,
    required this.userCtrl,
    required this.passCtrl,
    this.userErr,
    this.passErr,
    required this.loading,
    required this.onChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AppTextField(
        label: 'Foydalanuvchi nomi',
        hint: 'username',
        icon: Icons.person_outline_rounded,
        controller: userCtrl,
        error: userErr,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Parol',
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        controller: passCtrl,
        isPassword: true,
        error: passErr,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 28),
      AppButton(text: 'Kirish', onTap: onSubmit, loading: loading),
    ]);
  }
}

// ── Register Form ──────────────────────────────
class _RegisterForm extends StatelessWidget {
  final TextEditingController userCtrl,
      firstCtrl,
      lastCtrl,
      passCtrl,
      pass2Ctrl;
  final String? userErr, passErr, pass2Err;
  final bool loading;
  final VoidCallback onChanged, onSubmit;

  const _RegisterForm({
    super.key,
    required this.userCtrl,
    required this.firstCtrl,
    required this.lastCtrl,
    required this.passCtrl,
    required this.pass2Ctrl,
    this.userErr,
    this.passErr,
    this.pass2Err,
    required this.loading,
    required this.onChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AppTextField(
        label: 'Foydalanuvchi nomi *',
        hint: 'username',
        icon: Icons.person_outline_rounded,
        controller: userCtrl,
        error: userErr,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: AppTextField(
            label: 'Ism',
            hint: 'Ism',
            icon: Icons.badge_outlined,
            controller: firstCtrl,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppTextField(
            label: 'Familiya',
            hint: 'Familiya',
            icon: Icons.badge_outlined,
            controller: lastCtrl,
          ),
        ),
      ]),
      const SizedBox(height: 12),
      AppTextField(
        label: 'Parol *',
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        controller: passCtrl,
        isPassword: true,
        error: passErr,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 12),
      AppTextField(
        label: 'Parolni tasdiqlang *',
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        controller: pass2Ctrl,
        isPassword: true,
        error: pass2Err,
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: 28),
      AppButton(
        text: "Ro'yxatdan o'tish",
        onTap: onSubmit,
        loading: loading,
      ),
    ]);
  }
}
