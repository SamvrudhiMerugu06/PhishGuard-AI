import 'package:flutter/material.dart';
import '../models/scam_report.dart';
import '../widgets/verdict_style.dart';

class VerdictScreen extends StatelessWidget {
  final ScamReport report;
  const VerdictScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final s = styleFor(report.kind);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: PageBody(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: s.color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(s.icon, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(s.label,
                  style: text.headlineMedium?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w800)),
              if (report.scamType != null)
                Text(report.scamType!,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 10),
              Text('Confidence ${(report.confidence * 100).round()}%',
                  style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 16),
          Text(report.explanation, style: text.bodyLarge?.copyWith(height: 1.45)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: s.color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('What to do: ${s.action}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          if (report.redFlags.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Why we think so', style: text.titleMedium),
            const SizedBox(height: 4),
            for (final f in report.redFlags)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(Icons.flag_outlined, color: s.color),
                title: Text(f),
              ),
          ],
          const SizedBox(height: 16),
          Text('Details', style: text.titleMedium),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: const Icon(Icons.person_outline),
            title: Text(report.sender ?? 'Sender not provided'),
          ),
          if (report.links.isEmpty)
            const ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(Icons.link_off),
              title: Text('No links found'),
            )
          else
            for (final l in report.links)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.link),
                title: SelectableText(l),
              ),
          const SizedBox(height: 20),
          OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Check another message')),
        ]),
      ),
    );
  }
}
