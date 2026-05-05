import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.onRatingSelected,
    this.size = 28,
  });

  final int rating;
  final ValueChanged<int>? onRatingSelected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(5, (int index) {
        final int star = index + 1;
        final bool isActive = star <= rating;
        return InkWell(
          onTap: onRatingSelected == null ? null : () => onRatingSelected!(star),
          borderRadius: BorderRadius.circular(100),
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              isActive ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isActive ? AppTheme.gold : const Color(0xFFCAD5E4),
              size: size,
            ),
          ),
        );
      }),
    );
  }
}
