import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/lang/tr.dart';
import '../../entities/dine_in.dart';

/// The kitchen and void tickets of a change just made. With a printer they are
/// already on their way, so there is nothing to show.
Future<void> showTicketsUnlessPrinted(BuildContext context, List<List<SlipLine>> slips) async {
  final auto = context.read<AppDependencies>().autoPrinter;
  var printed = auto != null;
  for (final lines in slips) {
    printed = printed &&
        lines.isNotEmpty &&
        lines.first.pdfUrl != null &&
        await auto!.target(lines.first.type, lines.first.printerId) != null;
  }
  if (!context.mounted) return;
  if (printed) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('اتبعت للطابعة', 'Sent to the printer'))));
    return;
  }
  await showDialog<void>(context: context, builder: (_) => ReceiptDialog(slips: slips));
}

/// Shows the printed lines of a check as a paper receipt.
class ReceiptDialog extends StatelessWidget {
  const ReceiptDialog({super.key, required this.slips});
  final List<List<SlipLine>> slips;

  /// "1 x Burger  107.50": a label and its amount.
  static final _amount = RegExp(r'^(.*?\S)\s{2,}(-?[\d,]+\.\d{2})$');
  static final _item = RegExp(r'^[\d.]+ x ');

  static const _ink = Color(0xFF222222);
  static const _faded = Color(0xFF777777);

  /// To the paper's printer, or to the one the cashier picks when there is none.
  Future<void> _print(BuildContext context, SlipLine job) async {
    final dependencies = context.read<AppDependencies>();
    final download = dependencies.download;
    if (download == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr('الطباعة منجحتش', 'Printing failed');
    final lang = context.lang;
    final url = job.pdfUrl!;
    try {
      final auto = dependencies.autoPrinter;
      if (auto != null && await auto.target(job.type, job.printerId) != null) {
        await auto.printJobs([
          {'type': job.type, 'pdfUrl': url, 'printerId': job.printerId},
        ]);
        return;
      }
      final pdf = await download(url, lang);
      await Printing.layoutPdf(onLayout: (_) async => pdf);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$failed: $e')));
    }
  }

  Widget _divider() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -',
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: TextStyle(color: Color(0xFFBBBBBB)),
        ),
      );

  List<Widget> _lines(List<SlipLine> lines) {
    final out = <Widget>[];
    var items = false, totals = false;
    for (final line in lines) {
      final match = _amount.firstMatch(line.text);
      // A rule before the first item and another before the totals.
      if (!items && _item.hasMatch(line.text)) {
        items = true;
        out.add(_divider());
      } else if (items && !totals && match != null && !_item.hasMatch(line.text) && !line.text.startsWith(' ')) {
        totals = true;
        out.add(_divider());
      }
      final total = totals && match != null && (match[1]!.startsWith('Total') || match[1]!.startsWith('الإجمالي'));
      final style = TextStyle(
        color: _ink,
        fontSize: total || line.size > 1 ? 20 : 14,
        fontWeight: total || line.bold ? FontWeight.w800 : FontWeight.w500,
        height: 1.5,
      );
      if (line.text.startsWith(' ')) {
        out.add(Padding(
          padding: const EdgeInsetsDirectional.only(start: 18),
          child: Text(line.text.trim(), style: style.copyWith(color: _faded, fontSize: 12)),
        ));
      } else if (match != null) {
        out.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(match[1]!, style: style)),
          const SizedBox(width: 12),
          Text(match[2]!, style: style),
        ]));
      } else {
        out.add(Text(line.text, textAlign: TextAlign.center, style: style));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final (i, lines) in slips.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    // Paper stays white in the dark theme too.
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                        boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 10, offset: Offset(0, 3))],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _lines(lines)),
                    ),
                    if (lines.isNotEmpty && lines.first.pdfUrl != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton.icon(
                          onPressed: () => _print(context, lines.first),
                          icon: const Icon(Icons.print_outlined),
                          label: Text(context.tr('طباعة', 'Print')),
                        ),
                      ),
                  ],
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('تمام', 'OK'))),
            ),
          ]),
        ),
      );
}
