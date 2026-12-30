import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../data/repositories/shift_repository.dart';
import '../../entities/shift_status.dart';

/// Asks to continue or close when the shift time ends. It reads the profile
/// at the expected end time and when the app comes back to the front.
class ShiftWatcher extends StatefulWidget {
  const ShiftWatcher({super.key, required this.shifts, required this.onClose, required this.child, this.nudges});

  final ShiftRepository shifts;

  /// Asks for a look right away (the socket).
  final Stream<Object>? nudges;

  /// Completes when the cashier is back from whatever closing needed.
  final Future<void> Function(BuildContext context) onClose;
  final Widget child;

  @override
  State<ShiftWatcher> createState() => _ShiftWatcherState();
}

class _ShiftWatcherState extends State<ShiftWatcher> {
  static const _soon = Duration(seconds: 30);
  static const _longest = Duration(minutes: 10);

  Timer? _timer;
  StreamSubscription<Object>? _subscription;
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _subscription = widget.nudges?.listen((_) => _check());
    _check();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _subscription?.cancel();
    super.dispose();
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (mounted) _timer = Timer(delay, _check);
  }

  Future<void> _check() async {
    if (_busy || !mounted) return;
    _busy = true;
    _timer?.cancel();
    try {
      final shift = await widget.shifts.status();
      if (!mounted) return;
      if (shift == null || shift.continued) {
        // Nothing to ask now; another shift may be started later.
        _schedule(_longest);
      } else if (!shift.timeEnded) {
        // Capped, so a wrong device clock or a changed shift is noticed.
        var wait = shift.expectedEndAt?.difference(DateTime.now()) ?? _longest;
        if (wait > _longest) wait = _longest;
        _schedule(wait < _soon ? _soon : wait);
      } else if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
        // Not on top of a payment or another screen: ask once it is closed.
        _schedule(_soon);
      } else {
        await _ask(shift);
        _schedule(_soon);
      }
    } on Failure {
      _schedule(_soon);
    } finally {
      _busy = false;
    }
  }

  Future<void> _ask(ShiftStatus shift) async {
    final keepGoing = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(Icons.timer_off_outlined, size: 48),
          title: Text(context.tr('وقت الشيفت خلص', 'Your shift time has ended'), textAlign: TextAlign.center),
          content: Text(
            '${shift.name.isEmpty ? '' : '${shift.name}\n'}'
            '${context.tr('تكمل على نفس الشيفت (أوفر تايم) ولا تقفله؟', 'Keep working on the same shift (overtime), or close it?')}',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.tr('قفل الشيفت', 'Close shift')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.tr('استمرار', 'Continue')),
            ),
          ],
        ),
      ),
    );
    if (keepGoing == null || !mounted) return;
    if (!keepGoing) return widget.onClose(context);
    try {
      await widget.shifts.continueShift();
    } on Failure catch (e) {
      // The server says the time has not ended: there is nothing to continue.
      if (e is ServerFailure && e.reason == 'SHIFT_TIME_NOT_ENDED') return;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
