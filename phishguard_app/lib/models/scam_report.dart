// Local stand-in for the Serverpod-generated model. Field names match the
// agreed contract (scam_report.spy.yaml). When the generated client is ready,
// delete this file and import the generated ScamReport instead; the screens
// only use the fields below plus the `kind` extension.
class ScamReport {
  final String message;
  final String? sender;
  final String verdict; // safe | suspicious | scam | review
  final double confidence; // 0..1
  final String? scamType;
  final String explanation;
  final List<String> redFlags;
  final List<String> links;
  final DateTime createdAt;

  const ScamReport({
    required this.message,
    this.sender,
    required this.verdict,
    required this.confidence,
    this.scamType,
    required this.explanation,
    required this.redFlags,
    required this.links,
    required this.createdAt,
  });
}

enum Verdict { safe, suspicious, scam, review }

extension ScamReportX on ScamReport {
  Verdict get kind => switch (verdict) {
        'safe' => Verdict.safe,
        'suspicious' => Verdict.suspicious,
        'scam' => Verdict.scam,
        _ => Verdict.review,
      };
}

class TrendingScam {
  final String type;
  final int reports;
  final String exampleDomain;
  const TrendingScam(this.type, this.reports, this.exampleDomain);
}
