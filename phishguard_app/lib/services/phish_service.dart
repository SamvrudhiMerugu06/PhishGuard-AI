import 'package:flutter/foundation.dart';
import '../models/scam_report.dart';

abstract class PhishService {
  /// Bumps whenever history changes so screens can refresh.
  final ValueNotifier<int> changes = ValueNotifier(0);

  Future<ScamReport> analyze(String message, String? sender);
  Future<List<ScamReport>> history();
  Future<List<TrendingScam>> trending();
}

/// The one instance every screen uses. Swap this line to go live:
///   final PhishService phish = ServerpodPhishService();
final PhishService phish = MockPhishService();

// ---------------------------------------------------------------------------
// Real implementation (uncomment once the generated client exists)
// ---------------------------------------------------------------------------
// class ServerpodPhishService extends PhishService {
//   // Android emulator: 10.0.2.2. iOS simulator/desktop: localhost.
//   final client = Client('http://10.0.2.2:8080/')
//     ..connectivityMonitor = FlutterConnectivityMonitor();
//
//   @override
//   Future<ScamReport> analyze(String m, String? s) async {
//     final r = await client.phish.analyze(m, s);
//     changes.value++;
//     return r;
//   }
//   @override
//   Future<List<ScamReport>> history() => client.phish.history();
//   @override
//   Future<List<TrendingScam>> trending() async =>
//       (await client.phish.trending()).map(...).toList();
// }

// ---------------------------------------------------------------------------
// Mock implementation: lets you build and demo with no backend
// ---------------------------------------------------------------------------
class MockPhishService extends PhishService {
  final List<ScamReport> _history = [];

  @override
  Future<ScamReport> analyze(String message, String? sender) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final r = _classify(message, sender);
    _history.insert(0, r);
    changes.value++;
    return r;
  }

  @override
  Future<List<ScamReport>> history() async => List.unmodifiable(_history);

  @override
  Future<List<TrendingScam>> trending() async => const [
        TrendingScam('Fake job: registration fee', 128, 'careers-hiring-india.xyz'),
        TrendingScam('Bank KYC update link', 96, 'sbi-kyc-update.top'),
        TrendingScam('UPI refund request', 74, 'refund-npci-help.in'),
        TrendingScam('Courier customs fee', 51, 'india-post-track.top'),
        TrendingScam('Electricity bill disconnection', 43, 'tgspdcl-pay.xyz'),
      ];

  ScamReport _classify(String m, String? s) {
    final t = m.toLowerCase();
    final links = RegExp(r'https?://\S+|bit\.ly/\S+')
        .allMatches(m)
        .map((x) => x.group(0)!)
        .toList();
    ScamReport build(String v, double c, String? type, String why,
            List<String> flags) =>
        ScamReport(
          message: m,
          sender: s,
          verdict: v,
          confidence: c,
          scamType: type,
          explanation: why,
          redFlags: flags,
          links: links,
          createdAt: DateTime.now(),
        );

    final feeWords = ['fee', 'deposit', 'registration'];
    final jobWords = ['job', 'offer', 'hiring', 'work from home', 'salary'];
    if (feeWords.any(t.contains) && jobWords.any(t.contains)) {
      return build(
        'scam', 0.96, 'Fake job offer',
        'This looks like a fake job offer. Real employers never ask you to pay a fee to get hired. Do not send money or share documents.',
        ['Asks for a payment before the job starts', 'Salary promise is unusually high', 'No company name or interview process'],
      );
    }
    if ((t.contains('kyc') || t.contains('account') && t.contains('block')) &&
        links.isNotEmpty) {
      return build(
        'scam', 0.93, 'Bank impersonation',
        'This pretends to be your bank. Banks do not ask you to update KYC through a link in a message. Open your bank app directly instead.',
        ['Threatens to block your account', 'Link does not go to an official bank website', 'Creates urgency'],
      );
    }
    if (t.contains('refund') && (t.contains('upi') || t.contains('pin'))) {
      return build(
        'scam', 0.9, 'UPI refund scam',
        'You never need to enter your UPI PIN to receive money. Anyone asking for it is trying to take money from your account.',
        ['Asks for UPI PIN or a collect-request approval', 'Unexpected refund'],
      );
    }
    if (t.contains('otp') && links.isEmpty && t.contains('do not share')) {
      return build(
        'safe', 0.88, null,
        'This looks like a normal one-time password message. It has no links and warns you not to share the code. Do not share it with anyone.',
        [],
      );
    }
    if (links.isNotEmpty) {
      return build(
        'suspicious', 0.62, 'Unknown link',
        'There is a link we could not verify. Do not tap it until you confirm who sent this message.',
        ['Contains a link from an unverified domain'],
      );
    }
    if (t.contains('urgent')) {
      return build(
        'review', 0.45, null,
        'We could not decide on this one. A person on our team will review it and update this result.',
        ['Urgent tone, but no clear scam pattern'],
      );
    }
    return build(
      'safe', 0.85, null,
      'We found no links, payment requests or scam patterns in this message.',
      [],
    );
  }
}
