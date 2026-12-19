
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ReviewEndpoint extends Endpoint {
  void _check(Session s, String key) {
    if (key != s.passwords['reviewerKey']) {
      throw Exception('Not authorized');
    }
  }

  Future<List<ReviewQueueItem>> reviewQueue(
    Session session,
    String key,
  ) async {
    _check(session, key);
    return ReviewQueueItem.db.find(
      session,
      where: (t) => t.resolved.equals(false),
      orderBy: (t) => t.createdAt,
    );
  }

  Future<void> resolveReview(
    Session session,
    String key,
    int itemId,
    Verdict verdict,
    String? note,
  ) async {
    _check(session, key);
    final item = await ReviewQueueItem.db.findById(session, itemId);
    if (item == null) throw ArgumentError('Review item not found');

    await ReviewQueueItem.db.updateRow(
      session,
      item.copyWith(
        resolved: true,
        finalVerdict: verdict,
        reviewerNote: note,
      ),
    );

    final report = await ScamReport.db.findById(session, item.reportId);
    if (report != null) {
      await ScamReport.db.updateRow(
        session,
        report.copyWith(verdict: verdict, status: JobStatus.done),
      );
    }
  }
}
