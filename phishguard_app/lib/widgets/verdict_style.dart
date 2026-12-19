import 'package:flutter/material.dart';
import '../models/scam_report.dart';
import '../theme.dart';

class VerdictStyle {
  final Color color;
  final String label;
  final String action;
  final IconData icon;
  const VerdictStyle(this.color, this.label, this.action, this.icon);
}

VerdictStyle styleFor(Verdict v) => switch (v) {
      Verdict.safe => const VerdictStyle(Pg.safe, 'Looks safe',
          'No action needed. Stay careful with links.', Icons.verified_outlined),
      Verdict.suspicious => const VerdictStyle(Pg.warn, 'Suspicious',
          'Do not tap links or reply until you confirm the sender.', Icons.warning_amber_rounded),
      Verdict.scam => const VerdictStyle(Pg.scam, 'Likely a scam',
          'Do not reply, pay or share any details. Block the sender.', Icons.gpp_bad_outlined),
      Verdict.review => const VerdictStyle(Pg.review, 'Under human review',
          'A person is checking this. Treat it as unsafe until then.', Icons.hourglass_top_rounded),
    };

class VerdictChip extends StatelessWidget {
  final Verdict verdict;
  const VerdictChip(this.verdict, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = styleFor(verdict);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: s.color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(s.icon, size: 16, color: s.color),
        const SizedBox(width: 4),
        Text(s.label,
            style: TextStyle(
                color: s.color, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}

/// Keeps content readable on tablets, desktop and web.
class PageBody extends StatelessWidget {
  final Widget child;
  const PageBody({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640), child: child),
      );
}
