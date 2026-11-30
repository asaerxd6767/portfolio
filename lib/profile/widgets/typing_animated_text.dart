import 'dart:async';

import 'package:material_ui/material_ui.dart';

class TypingAnimatedText extends StatefulWidget {
  const TypingAnimatedText({
    super.key,
    required this.texts,
    this.style,
    this.typingSpeed = const Duration(milliseconds: 80),
    this.deletingSpeed = const Duration(milliseconds: 40),
    this.pauseDuration = const Duration(seconds: 2),
  });

  final List<String> texts;
  final TextStyle? style;
  final Duration typingSpeed;
  final Duration deletingSpeed;
  final Duration pauseDuration;

  @override
  State<TypingAnimatedText> createState() => _TypingAnimatedTextState();
}

class _TypingAnimatedTextState extends State<TypingAnimatedText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cursorController;
  Timer? _typingTimer;
  int _textIndex = 0;
  int _charIndex = 0;
  bool _isDeleting = false;
  String _currentText = '';

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);

    _startTyping();
  }

  void _schedule(Duration delay, VoidCallback action) {
    _typingTimer?.cancel();
    _typingTimer = Timer(delay, () {
      if (!mounted) return;
      action();
    });
  }

  void _startTyping() {
    final text = widget.texts[_textIndex];

    if (!_isDeleting) {
      if (_charIndex < text.length) {
        _schedule(widget.typingSpeed, () {
          setState(() {
            _charIndex++;
            _currentText = text.substring(0, _charIndex);
          });
          _startTyping();
        });
      } else {
        _schedule(widget.pauseDuration, () {
          setState(() => _isDeleting = true);
          _startTyping();
        });
      }
    } else {
      if (_charIndex > 0) {
        _schedule(widget.deletingSpeed, () {
          setState(() {
            _charIndex--;
            _currentText = text.substring(0, _charIndex);
          });
          _startTyping();
        });
      } else {
        _isDeleting = false;
        _textIndex = (_textIndex + 1) % widget.texts.length;
        _startTyping();
      }
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(_currentText, style: widget.style),
        FadeTransition(
          opacity: _cursorController,
          child: Text(
            '|',
            style: widget.style?.copyWith(fontWeight: FontWeight.w300),
          ),
        ),
      ],
    );
  }
}
