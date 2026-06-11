import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/speech_service.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';

class VoiceInputSheet extends StatefulWidget {
  const VoiceInputSheet({super.key});

  @override
  State<VoiceInputSheet> createState() => _VoiceInputSheetState();
}

class _VoiceInputSheetState extends State<VoiceInputSheet>
    with SingleTickerProviderStateMixin {
  final SpeechService _speechService = SpeechService();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  bool _isListening    = false;
  bool _isProcessing   = false;
  String _transcript   = '';
  String _statusText   = 'Tap the mic to speak';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.stop();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speechService.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speechService.stopListening();
      setState(() {
        _isListening  = false;
        _statusText   = 'Processing...';
      });
      _pulseController.stop();
      _processTranscript();
    } else {
      setState(() {
        _transcript  = '';
        _statusText  = 'Listening...';
        _isListening = true;
      });
      _pulseController.repeat(reverse: true);

      await _speechService.startListening(
        onResult: (text) {
          if (mounted) setState(() => _transcript = text);
        },
        onDone: () {
          if (mounted) {
            setState(() {
              _isListening = false;
              _statusText  = 'Processing with AI...';
            });
            _pulseController.stop();
            _processTranscript();
          }
        },
      );
    }
  }

  void _processTranscript() {
    if (_transcript.trim().isEmpty) {
      setState(() => _statusText = 'Nothing heard. Try again.');
      return;
    }
    setState(() => _isProcessing = true);
    context.read<TaskBloc>().add(ProcessVoiceEvent(_transcript));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          Text('Voice Task Creator',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Speak naturally — AI will extract tasks for you',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 36),

          // Mic button
          GestureDetector(
            onTap: _isProcessing ? null : _toggleListening,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                scale: _isListening ? _pulseAnim.value : 1.0,
                child: child,
              ),
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening
                      ? Colors.red
                      : Theme.of(context).colorScheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: (_isListening
                          ? Colors.red
                          : Theme.of(context).colorScheme.primary)
                          .withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Status
          Text(
            _statusText,
            style: TextStyle(
              color: _isListening ? Colors.red : Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // Live transcript
          if (_transcript.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                '"$_transcript"',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade800,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Tip
          Text(
            'Example: "Call the bank tomorrow and send report by Friday"',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
