import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class SectionHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const SectionHeading({
    super.key,
    required this.title,
    this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              action!,
              style: AppTextStyles.sectionAction.copyWith(
                decoration: TextDecoration.underline,
              ),
            ),
          ),
      ],
    );
  }
}
