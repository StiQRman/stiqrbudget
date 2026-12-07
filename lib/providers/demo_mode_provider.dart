import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True when running inside the isolated, in-memory `/demo` experience.
/// When true, all local storage, secure storage, and cloud sync calls are skipped.
final isDemoModeProvider = Provider<bool>((ref) => false);

/// Shows a clean prompt when a user tries to use account-only features
/// (CSV Export, QR Share / Collaborate, or Cloud Sync) inside `/demo`.
Future<void> showDemoAccountPrompt(
  BuildContext context, {
  String message =
      'Create an account to save, sync, and export your own budget.',
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Create an Account'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Keep Exploring'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            Navigator.of(context, rootNavigator: true).pushNamed('/budget');
          },
          child: const Text('Create Account'),
        ),
      ],
    ),
  );
}
