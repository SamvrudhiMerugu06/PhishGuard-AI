import 'package:phishguard_client/phishguard_client.dart';

void main() async {
final client = Client('http://127.0.0.1:8080/');
  final report = await client.scam.analyze(
  'Your bank account requires verification immediately. Click https://bit.ly/joboffer to avoid account suspension.',
  'support@fakebank.in',
);

  print('Job ID: ${report.jobId}');
  print('Status: ${report.status}');
  print('Verdict: ${report.verdict}');
  print('Confidence: ${report.confidence}');
  print('Scam type: ${report.scamType}');
  print('Red flags: ${report.redFlags}');
  print('Explanation: ${report.explanation}');
}