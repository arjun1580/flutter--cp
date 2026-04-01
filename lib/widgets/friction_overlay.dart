import 'package:flutter/material.dart';
import 'dart:async';

class FrictionOverlay extends StatefulWidget {
  final int frictionLevel;
  final String appName;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  const FrictionOverlay({
    required this.frictionLevel,
    required this.appName,
    required this.onCancel,
    required this.onContinue,
    super.key,
  });

  @override
  State<FrictionOverlay> createState() => _FrictionOverlayState();
}

class _FrictionOverlayState extends State<FrictionOverlay> {
  int _secondsRemaining = 15;
  Timer? _timer;
  bool _isHolding = false;
  double _holdProgress = 0.0;
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    if (widget.frictionLevel >= 1) {
      _secondsRemaining = widget.frictionLevel * 10;
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  void _onHoldStart() {
    if (_secondsRemaining > 0) return;
    setState(() => _isHolding = true);
    _holdTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _holdProgress += 0.01;
        if (_holdProgress >= 1.0) {
          _holdTimer?.cancel();
          widget.onContinue();
        }
      });
    });
  }

  void _onHoldEnd() {
    _holdTimer?.cancel();
    setState(() {
      _isHolding = false;
      _holdProgress = 0.0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_clock, size: 80, color: Colors.amber),
              const SizedBox(height: 24),
              Text(
                'MindLock Intervention',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                'You are trying to open ${widget.appName}.',
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (_secondsRemaining > 0) ...[
                Text(
                  'Opening in $_secondsRemaining seconds...',
                  style: const TextStyle(fontSize: 24, color: Colors.amber, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('Take a deep breath and reconsider.', style: TextStyle(color: Colors.white54)),
              ] else ...[
                const Text(
                  'Friction complete. To continue, hold the button for 10 seconds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.lightGreenAccent),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onLongPressStart: (_) => _onHoldStart(),
                  onLongPressEnd: (_) => _onHoldEnd(),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          value: _holdProgress,
                          strokeWidth: 8,
                          color: Colors.lightGreenAccent,
                        ),
                      ),
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white10,
                        child: Icon(Icons.touch_app, size: 40, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 48),
              OutlinedButton(
                onPressed: widget.onCancel,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Cancel & Save My Streak', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
