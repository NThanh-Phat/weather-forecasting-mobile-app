import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyDataCard extends StatelessWidget {
  final String message;

  const EmptyDataCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.lineColor),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.black54, fontSize: 12),
      ),
    );
  }
}
