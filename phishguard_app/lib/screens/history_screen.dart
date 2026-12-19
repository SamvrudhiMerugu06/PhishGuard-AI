import 'package:flutter/material.dart';
import '../models/scam_report.dart';
import '../services/phish_service.dart';
import '../theme.dart';
import '../widgets/verdict_style.dart';
import 'verdict_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => PageBody(
        child: ValueListenableBuilder<int>(
          valueListenable: phish.changes,
          builder: (_, __, ___) => FutureBuilder<List<ScamReport>>(
            future: phish.history(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return const Center(child: Text('Could not load your history.'));
              }
              final items = snap.data ?? [];
              if (items.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                        'Nothing checked yet. Messages you check will show up here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Pg.review)),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Text('History',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800));
                  }
                  final r = items[i - 1];
                  return Card(
                    elevation: 0,
                    color: Colors.white,
                    child: ListTile(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => VerdictScreen(report: r))),
                      title: Text(r.message,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: VerdictChip(r.kind)),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
}
