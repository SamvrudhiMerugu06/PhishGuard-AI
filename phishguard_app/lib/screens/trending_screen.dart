import 'package:flutter/material.dart';
import '../models/scam_report.dart';
import '../services/phish_service.dart';
import '../theme.dart';
import '../widgets/verdict_style.dart';

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) => PageBody(
        child: FutureBuilder<List<TrendingScam>>(
          future: phish.trending(),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snap.data ?? [];
            if (items.isEmpty) {
              return const Center(child: Text('No scams reported this week.'));
            }
            final max = items.map((e) => e.reports).reduce((a, b) => a > b ? a : b);
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text('Trending scams',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Most reported in the last 7 days'),
              const SizedBox(height: 16),
              for (final t in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                          child: Text(t.type,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16))),
                      Text('${t.reports} reports'),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: t.reports / max,
                        minHeight: 8,
                        color: Pg.scam,
                        backgroundColor: Pg.scam.withAlpha(30),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Example: ${t.exampleDomain}',
                        style: const TextStyle(color: Pg.review, fontSize: 13)),
                  ]),
                ),
            ]);
          },
        ),
      );
}
