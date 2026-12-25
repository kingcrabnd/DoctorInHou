import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/widgets/error_view.dart';

/// Reusable widget that renders a Riverpod [AsyncValue] consistently.
class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({
    required this.value,
    required this.data,
    super.key,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading ?? const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        final message = error is AppException ? error.message : null;
        return ErrorView(
          message: message,
          onRetry: onRetry,
        );
      },
    );
  }
}
