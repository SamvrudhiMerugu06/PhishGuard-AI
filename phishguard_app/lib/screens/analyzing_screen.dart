import 'dart:async';
import 'package:flutter/material.dart';
import '../models/scam_report.dart';
import '../services/phish_service.dart';
import '../theme.dart';
import '../widgets/verdict_style.dart';
import 'verdict_screen.dart';

const _steps = [
  'Finding links and sender details',
  'Checking threat databases',
  'Reading the message for scam patterns',
  'Writing your explanation',
];

class AnalyzingScreen extends StatefulWidget {
  final String message;
  final String? sender;
  const AnalyzingScreen({super.key, required this.message, this.sender});
  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  int _step = 0;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _run() async {
    setState(() {
      _error = null;
      _step = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (mounted && _step < _steps.length - 1) setState(() => _step++);
    });
    try {
      // Show the steps for at least ~2.8s so the progress reads clearly.
      final r = await Future.wait<Object?>([
        phish.analyze(widget.message, widget.sender),
        Future<void>.delayed(const Duration(milliseconds: 2800)),
      ]);
      _timer?.cancel();
      if (!mounted) return;
      setState(() => _step = _steps.length);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => VerdictScreen(report: r[0] as ScamReport)));
    } catch (_) {
      _timer?.cancel();
      if (mounted) {
        setState(() => _error =
            'We could not reach the server. Check your connection and try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Checking')),
        body: PageBody(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _error != null ? _errorView() : _stepsView(),
          ),
        ),
      );

  Widget _stepsView() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(children: [
                SizedBox(
                  width: 26,
                  height: 26,
                  child: i < _step
                      ? const Icon(Icons.check_circle, color: Pg.safe)
                      : i == _step
                          ? const Padding(
                              padding: EdgeInsets.all(3),
                              child: CircularProgressIndicator(strokeWidth: 2.5))
                          : const Icon(Icons.circle_outlined, color: Pg.review),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(_steps[i],
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: i == _step ? FontWeight.w700 : FontWeight.w400,
                          color: i > _step ? Pg.review : Pg.ink)),
                ),
              ]),
            ),
        ],
      );

  Widget _errorView() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 48, color: Pg.review),
          const SizedBox(height: 12),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton(onPressed: _run, child: const Text('Try again')),
        ],
      );
}
