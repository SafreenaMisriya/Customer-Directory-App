import 'package:flutter/material.dart';

class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    super.key,
    required this.imageUrl,
    required this.initials,
    this.radius = 24,
  });

  final String imageUrl;
  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = radius * 2;
    final fallback = Text(
      initials,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: scheme.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: imageUrl.isEmpty
              ? Center(child: fallback)
              : Image.network(
                  imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(child: fallback),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Center(child: fallback);
                  },
                ),
        ),
      ),
    );
  }
}
