import 'package:flutter/material.dart';
import '../widgets/verdict_style.dart';
import 'analyzing_screen.dart';

const _samples = {
  'Fake job offer':
      'Congratulations! You are selected for a work from home job, salary Rs 45,000/week. Pay a registration fee of Rs 999 to confirm your offer: http://careers-hiring-india.xyz/join',
  'Bank KYC':
      'Dear customer, your SBI account will be blocked today. Update KYC now: http://sbi-kyc-update.top/verify',
  'Real OTP':
      'Your OTP for login is 482913. Do not share it with anyone. Valid for 10 minutes.',
  'Unclear':
      'Urgent: please call me back as soon as you see this.',
};

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});
  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final _message = TextEditingController();
  final _sender = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    _sender.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _message.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Paste the message you want checked.');
      return;
    }
    setState(() => _error = null);
    final sender = _sender.text.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnalyzingScreen(
            message: text, sender: sender.isEmpty ? null : sender),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 8),
        Text('Is this message real?',
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Paste a message or email you are unsure about. We check the links and sender, then tell you what it is in plain words.',
            style: text.bodyMedium),
        const SizedBox(height: 20),
        TextField(
          controller: _message,
          maxLines: 8,
          minLines: 5,
          decoration: InputDecoration(
              hintText: 'Paste the message here',
              errorText: _error),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _sender,
          decoration: const InputDecoration(
              hintText: 'Sender email, phone number or UPI ID (optional)'),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _submit, child: const Text('Check message')),
        const SizedBox(height: 28),
        Text('Try an example', style: text.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in _samples.entries)
            ActionChip(
              label: Text(e.key),
              onPressed: () => setState(() {
                _message.text = e.value;
                _error = null;
              }),
            ),
        ]),
      ]),
    );
  }
}
