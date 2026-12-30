import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../di/app_dependencies.dart';
import 'realtime_service.dart';

/// Calls [onChange] when one of [events] arrives, or the socket reconnects. A
/// burst of events is one call.
class RealtimeListener extends StatefulWidget {
  const RealtimeListener({super.key, required this.events, required this.onChange, this.when, required this.child});

  final Set<String> events;

  /// Narrows the events to the ones about what is on screen.
  final bool Function(RealtimeEvent event)? when;
  final VoidCallback onChange;
  final Widget child;

  @override
  State<RealtimeListener> createState() => _RealtimeListenerState();
}

class _RealtimeListenerState extends State<RealtimeListener> {
  StreamSubscription<RealtimeEvent>? _subscription;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _subscription = context.read<AppDependencies>().realtime?.events.listen((event) {
      final wanted = event.name == RealtimeService.connected ||
          (widget.events.contains(event.name) && (widget.when?.call(event) ?? true));
      if (!wanted || (_timer?.isActive ?? false)) return;
      _timer = Timer(const Duration(milliseconds: 300), () => widget.onChange());
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
