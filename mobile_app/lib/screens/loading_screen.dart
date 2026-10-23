import 'package:flutter/material.dart';
import '../models/design_request.dart';
import '../services/api_service.dart';
import '../widgets/app_ui.dart';
import 'result_screen.dart';

class LoadingScreen extends StatefulWidget {
  final DesignRequest request;
  const LoadingScreen({super.key, required this.request});
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startGeneration();
  }

  Future<void> _startGeneration() async {
    setState(() => _errorMessage = null);
    try {
      final result = await ApiService.generateDesign(widget.request);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(originalImage: widget.request.imageFile, response: result)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final adding = widget.request.mode == DesignMode.addFurniture;
    return Scaffold(
      body: RoomAiBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: _errorMessage == null ? _ProgressState(adding: adding) : _ErrorState(message: _errorMessage!, retry: _startGeneration),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressState extends StatelessWidget {
  final bool adding;
  const _ProgressState({required this.adding});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FrostedCard(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 26),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 86, height: 86, decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle), child: const Icon(Icons.auto_awesome_rounded, size: 36)),
        const SizedBox(height: 24),
        Text(adding ? 'Placing your new piece' : 'Reimagining your room', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Text('ROOMAI is composing light, texture and form into a new space for you.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45), textAlign: TextAlign.center),
        const SizedBox(height: 26),
        const LinearProgressIndicator(minHeight: 4),
        const SizedBox(height: 14),
        Text('This can take up to a minute or two.', style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback retry;
  const _ErrorState({required this.message, required this.retry});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FrostedCard(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.cloud_off_rounded, color: scheme.error, size: 44),
        const SizedBox(height: 16),
        const Text('The room is still waiting', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 22),
        ElevatedButton.icon(onPressed: retry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try Again')),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Go Back')),
      ]),
    );
  }
}