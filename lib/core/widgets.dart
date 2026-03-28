import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'mock_data.dart';

// ─── AppTextField ─────────────────────────────────────────────────────────────
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;
  final TextInputAction? textInputAction;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: obscureText ? 1 : maxLines,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          validator: validator,
          textInputAction: textInputAction,
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(prefixIcon, color: AppColors.textHint, size: 20),
            )
                : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

// ─── PrimaryButton ────────────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final String label;
  final Color? color;
  final double? height;

  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.loading = false,
    this.color,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          disabledBackgroundColor: AppColors.primaryMid,
        ),
        child: loading
            ? const SizedBox(
          height: 22, width: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
        )
            : Text(label),
      ),
    );
  }
}

// ─── EmptyState ───────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyState({
    super.key, required this.icon, required this.title,
    this.subtitle, this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.primary, size: 42),
            ),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

// ─── SectionTitle ─────────────────────────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionTitle({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.headlineSmall)),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

// ─── SubjectChip ─────────────────────────────────────────────────────────────
class SubjectChip extends StatelessWidget {
  final String label;
  final bool small;

  const SubjectChip({super.key, required this.label, this.small = false});

  Color get _color {
    final idx = MockData.subjects.indexOf(label);
    if (idx < 0) return AppColors.primary;
    return AppColors.subjectColors[idx % AppColors.subjectColors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

// ─── GradeChip ───────────────────────────────────────────────────────────────
class GradeChip extends StatelessWidget {
  final int grade;
  final bool small;
  const GradeChip({super.key, required this.grade, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 7 : 9, vertical: small ? 2 : 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Gr. $grade',
        style: TextStyle(
          fontSize: small ? 10 : 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ─── PackageThumbnail ────────────────────────────────────────────────────────
class PackageThumbnailPlaceholder extends StatelessWidget {
  final String subject;
  final double? height;

  const PackageThumbnailPlaceholder({super.key, required this.subject, this.height});

  Color get _color {
    final idx = MockData.subjects.indexOf(subject);
    if (idx < 0) return AppColors.primary;
    return AppColors.subjectColors[idx % AppColors.subjectColors.length];
  }

  IconData get _icon {
    switch (subject) {
      case 'History':     return Icons.account_balance;
      case 'Science':     return Icons.science;
      case 'Geography':   return Icons.public;
      case 'Art':         return Icons.palette;
      case 'Mathematics': return Icons.functions;
      case 'Biology':     return Icons.biotech;
      case 'Technology':  return Icons.devices;
      default:            return Icons.view_in_ar;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: _color.withOpacity(0.10),
      child: Center(
        child: Icon(_icon, color: _color.withOpacity(0.5), size: 52),
      ),
    );
  }
}

// ─── BadgeTierWidget ─────────────────────────────────────────────────────────
class BadgeTierWidget extends StatelessWidget {
  final BadgeModel badge;
  final bool earned;
  final bool large;

  const BadgeTierWidget({super.key, required this.badge, this.earned = false, this.large = false});

  Color get _tierColor {
    switch (badge.tier) {
      case BadgeTier.gold:   return AppColors.gold;
      case BadgeTier.silver: return AppColors.silver;
      case BadgeTier.bronze: return AppColors.bronze;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = large ? 72.0 : 56.0;
    return Opacity(
      opacity: earned ? 1.0 : 0.35,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size, height: size,
            decoration: BoxDecoration(
              color: earned ? _tierColor.withOpacity(0.12) : AppColors.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: earned ? _tierColor : AppColors.border, width: 2),
            ),
            child: Center(
              child: Text(badge.icon, style: TextStyle(fontSize: large ? 32 : 24)),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: size,
            child: Text(
              badge.name,
              style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600,
                color: earned ? AppColors.textPrimary : AppColors.textHint,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PointsProgressBar ───────────────────────────────────────────────────────
class PointsProgressBar extends StatelessWidget {
  final int currentPoints;
  final int nextMilestone;
  final int prevMilestone;

  const PointsProgressBar({
    super.key,
    required this.currentPoints,
    required this.nextMilestone,
    required this.prevMilestone,
  });

  @override
  Widget build(BuildContext context) {
    final progress = nextMilestone > prevMilestone
        ? ((currentPoints - prevMilestone) / (nextMilestone - prevMilestone)).clamp(0.0, 1.0)
        : 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$currentPoints pts', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
            Text('$nextMilestone pts', style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.primarySurface,
            color: AppColors.primary,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ─── AuthErrorBanner ─────────────────────────────────────────────────────────
class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppColors.error, fontSize: 13, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

// ─── SuccessBanner ───────────────────────────────────────────────────────────
class SuccessBanner extends StatelessWidget {
  final String message;
  const SuccessBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.successSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: AppColors.success, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppColors.success, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
