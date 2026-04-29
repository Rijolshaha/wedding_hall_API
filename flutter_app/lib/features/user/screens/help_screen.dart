import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Yordam va qo\'llab-quvvatlash'),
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
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.help_rounded,
                      size: 60,
                      color: Colors.white,
                    ),
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 16),
                  Text(
                    'Sizga qanday yordam bera olamiz?',
                    style: AppTextStyles.headlineWhite,
                    textAlign: TextAlign.center,
                  ).animate(delay: 100.ms).fade(duration: 300.ms),
                ],
              ),
            ),

            // FAQ Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tez-tez so\'raladigan savollar',
                          style: AppTextStyles.headline4)
                      .animate(delay: 150.ms)
                      .fade(duration: 300.ms),
                  const SizedBox(height: 16),

                  _buildFAQItem(
                    question: 'Qanday qilib bron qilish mumkin?',
                    answer:
                        'To\'yxonani tanlang, "Bron qilish" tugmasini bosing, sanani va mehmonlar sonini kiriting.',
                    icon: Icons.event_rounded,
                    color: Colors.blue,
                  )
                      .animate(delay: 200.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildFAQItem(
                    question: 'Bronni qanday bekor qilish mumkin?',
                    answer:
                        '"Bronlarim" bo\'limiga o\'ting, kerakli bronni toping va "Bekor qilish" tugmasini bosing.',
                    icon: Icons.cancel_rounded,
                    color: Colors.red,
                  )
                      .animate(delay: 250.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildFAQItem(
                    question:
                        'To\'yxonani sevimlilar ro\'yxatiga qanday qo\'shish mumkin?',
                    answer:
                        'To\'yxona kartochkasidagi yurakcha belgisini bosing. Sevimlilar "Sevimlilar" bo\'limida ko\'rinadi.',
                    icon: Icons.favorite_rounded,
                    color: Colors.pink,
                  )
                      .animate(delay: 300.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildFAQItem(
                    question: 'To\'lov qanday amalga oshiriladi?',
                    answer:
                        'To\'lov to\'yxona egasi bilan bevosita kelishiladi. Ilova orqali faqat bron qilish amalga oshiriladi.',
                    icon: Icons.payment_rounded,
                    color: Colors.green,
                  )
                      .animate(delay: 350.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildFAQItem(
                    question: 'Parolni unutgan bo\'lsam nima qilish kerak?',
                    answer:
                        'Kirish sahifasida "Parolni unutdingizmi?" tugmasini bosing va ko\'rsatmalarga amal qiling.',
                    icon: Icons.lock_reset_rounded,
                    color: Colors.orange,
                  )
                      .animate(delay: 400.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 32),

                  // Contact section
                  Text('Biz bilan bog\'lanish', style: AppTextStyles.headline4)
                      .animate(delay: 450.ms)
                      .fade(duration: 300.ms),
                  const SizedBox(height: 16),

                  _buildContactCard(
                    icon: Icons.phone_rounded,
                    title: 'Telefon',
                    value: '+998 XX XXX XX XX',
                    color: Colors.blue,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Telefon qo\'ng\'irog\'i tez orada qo\'shiladi'),
                          backgroundColor: Colors.blue,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  )
                      .animate(delay: 500.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildContactCard(
                    icon: Icons.email_rounded,
                    title: 'Email',
                    value: 'support@farganawedding.uz',
                    color: Colors.red,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Email yuborish tez orada qo\'shiladi'),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  )
                      .animate(delay: 550.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildContactCard(
                    icon: Icons.telegram_rounded,
                    title: 'Telegram',
                    value: '@farganawedding',
                    color: Colors.cyan,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Telegram ochish tez orada qo\'shiladi'),
                          backgroundColor: Colors.cyan,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  )
                      .animate(delay: 600.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 32),

                  // Feedback section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.shadow2,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.feedback_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Fikr-mulohaza qoldiring',
                          style: AppTextStyles.headline4
                              .copyWith(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ilovani yaxshilashga yordam bering',
                          style: AppTextStyles.body3
                              .copyWith(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            _showFeedbackDialog(context);
                          },
                          icon: const Icon(Icons.send_rounded, size: 20),
                          label: const Text('Fikr yuborish'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate(delay: 650.ms)
                      .fade(duration: 300.ms)
                      .scale(begin: const Offset(0.9, 0.9)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({
    required String question,
    required String answer,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(question, style: AppTextStyles.body2),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          children: [
            Text(
              answer,
              style: AppTextStyles.body3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.caption),
                      const SizedBox(height: 2),
                      Text(value, style: AppTextStyles.body2),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textHint,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.feedback_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Fikr-mulohaza', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: TextField(
          controller: feedbackController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Fikringizni yozing...',
            hintStyle: AppTextStyles.caption,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('✅ Fikringiz uchun rahmat!'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Yuborish'),
          ),
        ],
      ),
    );
  }
}
