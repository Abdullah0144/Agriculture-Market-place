import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// A professional loading indicator with optional message.
class LoadingIndicator extends StatelessWidget {
  final String? message;
  final bool isOverlay;

  const LoadingIndicator({super.key, this.message, this.isOverlay = false});

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(strokeWidth: 2.5),
        if (message != null) ...[
          AppSpacing.verticalGapLg,
          Text(
            message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );

    if (isOverlay) {
      return Container(
        color: Colors.black26,
        child: Center(child: content),
      );
    }

    return Center(child: content);
  }
}
