import 'package:phishguard_client/phishguard_client.dart';

void main() async {
  final client = Client('http://127.0.0.1:8080/');
  const reviewerKey = 'any-long-random-string'; // use the value you set

  final history = await client.scam.history();
  print('History: ${history.length} reports');

  final trending = await client.scam.trending();
  for (final t in trending) {
    print('Trending: ${t.category} x${t.reportCount}');
  }

  final queue = await client.review.reviewQueue(reviewerKey);
  print('Review queue: ${queue.length} items');

  if (queue.isNotEmpty) {
    await client.review.resolveReview(
        reviewerKey, queue.first.id!, Verdict.scam, 'Checked manually');
    print('Resolved item ${queue.first.id}');
    final after = await client.review.reviewQueue(reviewerKey);
    print('Queue after: ${after.length} items');
  }
}