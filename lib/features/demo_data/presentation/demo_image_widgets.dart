import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';

class DemoImageCard extends StatelessWidget {
  const DemoImageCard({super.key, required this.assetPath, this.height = 132});

  final String? assetPath;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: assetPath == null
            ? const _FallbackImage()
            : Image.asset(
                assetPath!,
                cacheWidth: 640,
                cacheHeight: (height * 2).round(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _FallbackImage(),
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) return child;
                  return const _FallbackImage();
                },
              ),
      ),
    );
  }
}

class DemoAvatar extends StatelessWidget {
  const DemoAvatar({super.key, required this.assetPath, required this.label});

  final String? assetPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.accentSurface,
      backgroundImage: assetPath == null ? null : AssetImage(assetPath!),
      onBackgroundImageError: assetPath == null ? null : (_, _) {},
      child: assetPath == null
          ? Text(
              label.trim().isEmpty ? '?' : label.trim()[0].toUpperCase(),
              style: const TextStyle(
                color: AppColors.brand,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _FallbackImage extends StatelessWidget {
  const _FallbackImage();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.accentSurface,
    child: Center(
      child: Icon(
        Icons.home_repair_service_outlined,
        color: AppColors.brand,
        size: 34,
      ),
    ),
  );
}
