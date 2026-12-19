
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../services/analysis_service.dart';

class ScamEndpoint extends Endpoint {
  /// Saves the message, analyzes it, and returns the finished report.
  Future<ScamReport> analyze(
    Session session,
    String message,
    String? sender,
  ) async {
    if (message.trim().isEmpty || message.length > 10000) {
      throw ArgumentError('Message must be between 1 and 10000 characters');
    }

    final report = await ScamReport.db.insertRow(
      session,
      ScamReport(
        jobId: const Uuid().v4(),
        rawMessage: message,
        senderInfo: sender,
        status: JobStatus.pending,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    // Runs the checks. Never throws: failures are saved on the report.
    await AnalysisService.run(session, report);

    // Return the updated version
    final updated = await ScamReport.db.findById(session, report.id!);
    return updated ?? report;
  }

  Future<ScamReport?> getReport(Session session, String jobId) {
    return ScamReport.db.findFirstRow(
      session,
      where: (t) => t.jobId.equals(jobId),
    );
  }

  Future<List<ExtractedEntity>> getEntities(Session session, int reportId) {
    return ExtractedEntity.db.find(
      session,
      where: (t) => t.reportId.equals(reportId),
    );
  }

  Future<List<ScamReport>> history(Session session) {
    return ScamReport.db.find(
      session,
      orderBy: (t) => t.createdAt.desc(),
      limit: 20,
    );
  }

  Future<List<TrendingScam>> trending(Session session) {
    return TrendingScam.db.find(
      session,
      orderBy: (t) => t.reportCount.desc(),
      limit: 10,
    );
  }
}
