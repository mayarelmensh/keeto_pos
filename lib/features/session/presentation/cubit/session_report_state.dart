part of 'session_report_cubit.dart';

class SessionReportState {
  const SessionReportState({
    this.report,
    this.closed,
    this.loading = false,
    this.closing = false,
    this.hasOpenOrders = false,
    this.error,
  });

  final SessionReport? report; // session summary
  final SessionReport? closed; // close response (Z report)
  final bool loading, closing, hasOpenOrders;
  final String? error;
}
