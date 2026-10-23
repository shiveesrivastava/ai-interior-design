import 'package:flutter/material.dart';
import '../models/design_request.dart';
import '../widgets/app_ui.dart';
import 'ar_placement_screen.dart';
import 'upload_screen.dart';

const bool kArTest = bool.fromEnvironment('AR_TEST');

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openStudio(BuildContext context, DesignMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => UploadScreen(initialMode: mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: RoomAiBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(Icons.auto_awesome_rounded, color: scheme.onPrimary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Eyebrow('Room intelligence'),
                            SizedBox(height: 3),
                            Text('Your design studio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      RoundIconButton(icon: Icons.notifications_none_rounded, onPressed: () {}),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Your room, reimagined'),
                      const SizedBox(height: 10),
                      const Text('Make space for\nnew ideas.', style: TextStyle(fontSize: 31, height: 1.05, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Text('Choose how you want to transform your room today.', style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
                      const SizedBox(height: 18),
                      Row(children: [
                        _Stat(label: '2', caption: 'ways to create'),
                        const SizedBox(width: 10),
                        _Stat(label: 'AI', caption: 'design assisted'),
                        const SizedBox(width: 10),
                        _Stat(label: 'AR', caption: 'preview ready'),
                      ]),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Choose your starting point', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('2 options', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _CreationCard(
                        icon: Icons.auto_fix_high_rounded,
                        eyebrow: 'REFINE WHAT YOU HAVE',
                        title: 'Redesign room',
                        description: 'Restyle the furniture already in your room with a completely new atmosphere.',
                        accent: const Color(0xFFAEC3A6),
                        onTap: () => _openStudio(context, DesignMode.redesign),
                      ),
                      const SizedBox(height: 12),
                      _CreationCard(
                        icon: Icons.add_business_rounded,
                        eyebrow: 'BRING SOMETHING NEW',
                        title: 'Add furniture',
                        description: 'Choose a spot in your photo and add a new piece that belongs there.',
                        accent: const Color(0xFFC9B98D),
                        onTap: () => _openStudio(context, DesignMode.addFurniture),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: FrostedCard(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(width: 42, height: 42, decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.lightbulb_outline_rounded, color: scheme.primary)),
                          const SizedBox(width: 12),
                          Expanded(child: Text('For the best result, use a clear photo with good natural light.', style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4))),
                        ]),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(height: 1)),
                        const Text('How it works', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        Row(children: [
                          _HowStep(number: '01', label: 'Add a photo', color: scheme.primary),
                          _StepConnector(color: scheme.outline),
                          _HowStep(number: '02', label: 'Set the mood', color: scheme.primary),
                          _StepConnector(color: scheme.outline),
                          _HowStep(number: '03', label: 'See the result', color: scheme.primary),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
              if (kArTest)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                  sliver: SliverToBoxAdapter(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ArPlacementScreen(generatedImageUrl: 'https://picsum.photos/800/600' ))),
                      child: const Text('AR test (sample image)'),
                    ),
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String caption;
  const _Stat({required this.label, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(color: const Color(0x332D4435), borderRadius: BorderRadius.circular(15)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(caption, style: Theme.of(context).textTheme.labelSmall)]),
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  final String number;
  final String label;
  final Color color;
  const _HowStep({required this.number, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: color.withValues(alpha: .16), shape: BoxShape.circle), child: Text(number, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800))),
          const SizedBox(height: 7),
          Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  final Color color;
  const _StepConnector({required this.color});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(height: 1, color: color.withValues(alpha: .55), margin: const EdgeInsets.only(bottom: 22)));
}

class _CreationCard extends StatelessWidget {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
  final Color accent;
  final VoidCallback onTap;
  const _CreationCard({required this.icon, required this.eyebrow, required this.title, required this.description, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 15, 18),
        decoration: BoxDecoration(color: const Color(0xCC18221B), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF34443A)), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 12))]),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 52, height: 52, decoration: BoxDecoration(color: accent.withValues(alpha: .16), borderRadius: BorderRadius.circular(17)), child: Icon(icon, color: accent, size: 27)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(eyebrow, style: TextStyle(color: accent, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)), const SizedBox(height: 5), Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4))])),
            const SizedBox(width: 8),
            Padding(padding: const EdgeInsets.only(top: 3), child: Icon(Icons.arrow_forward_rounded, color: accent)),
          ],
        ),
      ),
    );
  }
}