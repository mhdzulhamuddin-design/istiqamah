import 'package:flutter/material.dart';
import '../../app/theme.dart';

class QuranLogo extends StatelessWidget {
  final double size;
  const QuranLogo({super.key, this.size = 72});
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark]),
        borderRadius: BorderRadius.circular(size * .22),
        border: Border.all(
            color: AppColors.secondary.withValues(alpha: .65), width: 1.5),
      ),
      child: Stack(alignment: Alignment.center, children: [
        Icon(Icons.nights_stay_rounded,
            size: size * .28, color: AppColors.secondary),
        Positioned(
            bottom: size * .16,
            child: Icon(Icons.menu_book_rounded,
                size: size * .47, color: Colors.white)),
      ]));
}
