import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/api_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'web_image_stub.dart'
    if (dart.library.html) 'web_image_web.dart' as web_image;

// ── App Button ────────────────────────────────
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool outlined;
  final Color? color;
  final double height;

  const AppButton({
    super.key,
    required this.text,
    this.onTap,
    this.loading = false,
    this.outlined = false,
    this.color,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.primary;
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: 150.ms,
        height: height,
        decoration: BoxDecoration(
          color: outlined
              ? Colors.transparent
              : (loading ? bg.withValues(alpha: 0.7) : bg),
          borderRadius: BorderRadius.circular(16),
          border: outlined ? Border.all(color: bg, width: 1.5) : null,
          boxShadow: outlined ? null : AppColors.shadow2,
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ))
              : Text(text,
                  style: outlined
                      ? AppTextStyles.button.copyWith(color: bg)
                      : AppTextStyles.button),
        ),
      ),
    );
  }
}

// ── App TextField ─────────────────────────────
class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? error;
  final Widget? prefix;
  final void Function(String)? onChanged;
  final int maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.error,
    this.prefix,
    this.onChanged,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword && _obscure,
          keyboardType: widget.keyboardType,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          validator: widget.validator,
          inputFormatters: widget.inputFormatters,
          style: AppTextStyles.body2,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextStyles.hintStyle,
            prefixIcon: widget.prefix ??
                Icon(widget.icon, color: AppColors.primary, size: 20),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                : null,
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.error, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
        AnimatedSize(
          duration: 200.ms,
          child: widget.error != null && widget.error!.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Row(children: [
                    const Icon(Icons.error_outline_rounded,
                        size: 14, color: AppColors.error),
                    const SizedBox(width: 4),
                    Text(widget.error!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.error)),
                  ]),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ── Status Badge ──────────────────────────────
class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  const StatusBadge({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text,
          style: AppTextStyles.caption
              .copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}

// ── Gold Divider ──────────────────────────────
class GoldDivider extends StatelessWidget {
  const GoldDivider({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Container(
            height: 0.5, color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Icon(Icons.diamond_outlined, size: 12, color: AppColors.gold),
      ),
      Expanded(
        child: Container(
            height: 0.5, color: AppColors.gold.withValues(alpha: 0.6)),
      ),
    ]);
  }
}

// ── Shimmer Box ───────────────────────────────
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(
          duration: 1200.ms,
          color: Colors.white.withValues(alpha: 0.6),
        );
  }
}

// ── Empty State ───────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 20),
          Text(title,
              style: AppTextStyles.headline4, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subtitle,
              style: AppTextStyles.body3, textAlign: TextAlign.center),
          if (buttonText != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 160,
              child: AppButton(text: buttonText!, onTap: onButton),
            ),
          ],
        ]),
      ),
    );
  }
}

// ── Hall Network Image ─────────────────────────
/// Handles CORS issues on Flutter Web by using Image.network with cacheWidth
/// and falls back gracefully on error. On mobile uses CachedNetworkImage.
class HallImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const HallImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    Widget imageWidget;

    if (url == null || url.isEmpty) {
      imageWidget = _placeholder();
    } else if (kIsWeb) {
      // Use native HTML <img> on web for cross-origin image reliability.
      imageWidget = web_image.buildWebImage(
        url: url,
        width: width,
        height: height,
        fit: fit,
      );
    } else {
      // On mobile: use CachedNetworkImage
      final (resolvedUrl, resolvedHeaders) = _resolveMobileImageRequest(url);
      imageWidget = CachedNetworkImage(
        imageUrl: resolvedUrl,
        httpHeaders: resolvedHeaders,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => _loading(),
        errorWidget: (_, u, err) {
          debugPrint('❌ HallImage mobile error: $u → $err');
          return _placeholder();
        },
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: imageWidget);
    }
    return imageWidget;
  }

  (String, Map<String, String>?) _resolveMobileImageRequest(String originalUrl) {
    final uri = Uri.tryParse(originalUrl);
    if (uri == null) return (originalUrl, null);

    final fallbackUri = ApiConstants.buildIpFallbackUri(uri);
    if (fallbackUri == null) return (originalUrl, null);

    // Keep Host header so backend routing still matches original domain.
    return (
      fallbackUri.toString(),
      const {'Host': ApiConstants.backendHost},
    );
  }

  Widget _loading() => Container(
        width: width,
        height: height,
        color: AppColors.border,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: AppColors.primaryTint,
        child: const Center(
          child: Icon(
            Icons.apartment_rounded,
            color: AppColors.primary,
            size: 40,
          ),
        ),
      );
}
