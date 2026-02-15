import 'package:flutter/material.dart';
import '../constants.dart';

class CustomSelectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;
  final Color? color; // Yeni özellik: Özel Renk

  const CustomSelectionCard({
    Key? key,
    required this.title,
    this.subtitle,
    this.icon,
    this.isSelected = false,
    required this.onTap,
    this.compact = false,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Varsayılan renk (eğer özel renk verilmezse primary kullanılır)
    final activeColor = color ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Seçiliyse rengin %20'si, değilse surface rengi veya çok hafif renk
          color: isSelected 
              ? activeColor.withOpacity(0.2) 
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            // Seçiliyse tam renk, değilse hafif gri veya rengin çok soluğu
            color: isSelected ? activeColor : AppColors.surfaceLight,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected) 
              BoxShadow(
                color: activeColor.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
          ],
        ),
        child: compact ? _buildCompactContent(activeColor) : _buildListContent(activeColor),
      ),
    );
  }

  Widget _buildListContent(Color activeColor) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? activeColor.withOpacity(0.2) : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected ? activeColor : AppColors.textSecondary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? activeColor : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (isSelected)
          Icon(Icons.check_circle_rounded, color: activeColor, size: 24),
      ],
    );
  }

  Widget _buildCompactContent(Color activeColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
               // Ikon arka planı: Seçiliyse renkli, değilse çok hafif renkli
              color: isSelected ? activeColor.withOpacity(0.2) : activeColor.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              // Ikon rengi: Her zaman aktif renk (daha canlı görünmesi için)
              color: activeColor,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.subheading.copyWith(
            color: isSelected ? activeColor : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
