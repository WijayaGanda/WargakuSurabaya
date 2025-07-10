import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class UserActivityDetector extends StatefulWidget {
  final Widget child;

  const UserActivityDetector({
    super.key,
    required this.child,
  });

  @override
  State<UserActivityDetector> createState() => _UserActivityDetectorState();
}

class _UserActivityDetectorState extends State<UserActivityDetector> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _updateActivity(),
      onPanUpdate: (_) => _updateActivity(),
      onScaleUpdate: (_) => _updateActivity(),
      child: Listener(
        onPointerDown: (_) => _updateActivity(),
        onPointerMove: (_) => _updateActivity(),
        onPointerUp: (_) => _updateActivity(),
        child: widget.child,
      ),
    );
  }

  void _updateActivity() {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoggedIn) {
      authProvider.updateActivity();
    }
  }
}
