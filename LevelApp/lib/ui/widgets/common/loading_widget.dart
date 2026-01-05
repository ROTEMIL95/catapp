// lib/ui/widgets/common/loading_widget.dart

import 'package:flutter/material.dart';

/// Reusable loading indicator widget
///
/// Displays a centered circular progress indicator with optional message.
/// Used consistently across the app for loading states.
///
/// NO business logic - pure presentation component.
class LoadingWidget extends StatelessWidget {
  /// Optional message to display below the loading indicator
  final String? message;

  const LoadingWidget({
    Key? key,
    this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 3,
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
