import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class AnalysisService {
  static const _timeout = Duration(seconds: 30);

  static Future<void> run(Session session, ScamReport report) async {
    try {
      final baseUrl = session.passwords['analysisUrl'];
      // final apiKey = session.passwords['analysisKey'];

      if (baseUrl == null) {
        await _sendToReview(
          session,
          report,
          'Analysis service is not configured',
        );
        return;
      }

      final res = await http
          .post(
            Uri.parse('$baseUrl/analyze'),
            headers: {
              'Content-Type': 'application/json',
              // 'X-API-Key': ?apiKey,
            },
            body: jsonEncode({
              'jobId': report.jobId,
              'message': report.rawMessage,
              'sender': report.senderInfo,
            }),
          )
          .timeout(_timeout);

      if (res.statusCode != 200) {
        await _sendToReview(
          session,
          report,
          'Analysis service returned ${res.statusCode}',
        );
        return;
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final verdict = _parseVerdict(data['verdict'] as String?);
      final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.0;
      final redFlags = ((data['redFlags'] as List?) ?? [])
          .map((e) => e.toString())
          .toList();
      final scamType = (data['scamType'] as String?) ?? 'other';
      final explanation =
          (data['explanation'] as String?) ?? 'No explanation was provided.';

      // Save the extracted links, numbers, UPI IDs and emails
      final entities = (data['entities'] as List?) ?? [];

      for (final e in entities) {
        final m = e as Map<String, dynamic>;

        await ExtractedEntity.db.insertRow(
          session,
          ExtractedEntity(
            reportId: report.id!,
            type: (m['type'] ?? 'unknown').toString(),
            value: (m['value'] ?? '').toString(),
            intel: m['intel']?.toString(),
          ),
        );
      }

      // Unclear or low-confidence results go to a human
      final needsReview = verdict == Verdict.unclear || confidence < 0.5;

      await ScamReport.db.updateRow(
        session,
        report.copyWith(
          status: needsReview ? JobStatus.needsReview : JobStatus.done,
          verdict: needsReview ? Verdict.unclear : verdict,
          confidence: confidence,
          scamType: scamType,
          redFlags: redFlags,
          explanation: explanation,
        ),
      );

      if (needsReview) {
        await ReviewQueueItem.db.insertRow(
          session,
          ReviewQueueItem(
            reportId: report.id!,
            resolved: false,
            createdAt: DateTime.now().toUtc(),
            reason: verdict == Verdict.unclear
                ? 'Engine returned unclear'
                : 'Low confidence (${confidence.toStringAsFixed(2)})',
          ),
        );
      } else if (verdict != Verdict.safe) {
        await _updateTrending(session, scamType, report.rawMessage);
      }
    } catch (e, st) {
      session.log(
        'Analysis failed: $e',
        level: LogLevel.error,
        stackTrace: st,
      );
      await _sendToReview(session, report, 'Analysis failed or timed out');
    }
  }

  static Verdict _parseVerdict(String? v) {
    switch (v) {
      case 'safe':
        return Verdict.safe;
      case 'suspicious':
        return Verdict.suspicious;
      case 'scam':
        return Verdict.scam;
      default:
        return Verdict.unclear;
    }
  }

  // Any failure ends up here: the user sees "Under Review", never a crash
  static Future<void> _sendToReview(
    Session session,
    ScamReport report,
    String reason,
  ) async {
    await ScamReport.db.updateRow(
      session,
      report.copyWith(
        status: JobStatus.needsReview,
        verdict: Verdict.unclear,
        explanation:
            'We could not fully analyze this message. A human reviewer will check it.',
        errorMessage: reason,
      ),
    );

    await ReviewQueueItem.db.insertRow(
      session,
      ReviewQueueItem(
        reportId: report.id!,
        resolved: false,
        createdAt: DateTime.now().toUtc(),
        reason: reason,
      ),
    );
  }

  static Future<void> _updateTrending(
    Session session,
    String category,
    String text,
  ) async {
    final existing = await TrendingScam.db.findFirstRow(
      session,
      where: (t) => t.category.equals(category),
    );

    final sample = text.length > 200 ? text.substring(0, 200) : text;

    if (existing == null) {
      await TrendingScam.db.insertRow(
        session,
        TrendingScam(
          category: category,
          sampleText: sample,
          reportCount: 1,
          lastSeen: DateTime.now().toUtc(),
        ),
      );
    } else {
      await TrendingScam.db.updateRow(
        session,
        existing.copyWith(
          reportCount: existing.reportCount + 1,
          lastSeen: DateTime.now().toUtc(),
        ),
      );
    }
  }
}
