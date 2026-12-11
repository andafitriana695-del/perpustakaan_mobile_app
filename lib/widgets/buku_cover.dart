import 'package:flutter/material.dart';

import '../config/theme.dart';

/// Cover buku — pakai gambar dari server kalau ada, fallback ke placeholder ikon.
class BukuCover extends StatelessWidget {
  final String? url;
  final double borderRadius;

  const BukuCover({super.key, this.url, this.borderRadius = 10});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: url != null
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _Placeholder(),
              )
            : const _Placeholder(),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.infoBg,
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 32),
    );
  }
}
