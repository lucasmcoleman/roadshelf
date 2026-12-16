import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login_screen.dart';

/// The car owns browsing and playback. This activity is only for parked setup;
/// it deliberately never opens the phone library, reader, or playback shell.
class AutomotiveSetupScreen extends StatelessWidget {
  const AutomotiveSetupScreen({
    super.key,
    required this.authenticated,
    required this.onSignOut,
  });

  final bool authenticated;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('RoadShelf setup'),
          leading: IconButton(
            tooltip: 'Return to car media',
            icon: const Icon(Icons.close),
            onPressed: () => SystemNavigator.pop(),
          ),
        ),
        body: authenticated
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 48),
                      const SizedBox(height: 16),
                      const Text('Connected to Audiobookshelf'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => SystemNavigator.pop(),
                        child: const Text('Return to car media'),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: onSignOut,
                        child: const Text('Sign out'),
                      ),
                      const SizedBox(height: 24),
                      const Text('RoadShelf is an unofficial automotive fork of Absorb.'),
                    ],
                  ),
                ),
              )
            : const LoginScreen(),
      );
}
