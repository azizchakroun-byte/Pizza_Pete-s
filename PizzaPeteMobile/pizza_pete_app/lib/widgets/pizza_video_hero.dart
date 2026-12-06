import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../pizza_pete_theme.dart';

class PizzaVideoHero extends StatefulWidget {
  const PizzaVideoHero({super.key});
  @override
  State<PizzaVideoHero> createState() => _PizzaVideoHeroState();
}
class _PizzaVideoHeroState extends State<PizzaVideoHero> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(
      'https://videos.pexels.com/video-files/5906043/5906043-hd_1920_1080_25fps.mp4',
    ));
    _initialize();
  }
  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      await _controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {}
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final width = constraints.maxWidth;
    final height = width < 420 ? 250.0 : width < 760 ? 300.0 : 380.0;
    return SizedBox(
    height: height,
    width: double.infinity,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(fit: StackFit.expand, children: [
        if (_ready)
          FittedBox(fit: BoxFit.cover, child: SizedBox(
            width: _controller.value.size.width,
            height: _controller.value.size.height,
            child: VideoPlayer(_controller),
          ))
        else
          Image.asset('assets/images/pizza_hero_poster.png', fit: BoxFit.cover),
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
            colors: [Color(0xE617110E), Color(0xAA17110E), Color(0x3317110E)]),
        )),
        Padding(padding: EdgeInsets.all(width < 420 ? 16 : 20), child: Row(children: [
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('PIZZA PETE’S  ·  AUTHENTIC ITALIAN', style: TextStyle(color: PizzaPeteTheme.basil, letterSpacing: 1.1, fontWeight: FontWeight.w800, fontSize: 11)),
            const SizedBox(height: 7),
            Text('MORE THAN\nJUST A PIZZA.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontSize: width < 420 ? 27 : 34, fontWeight: FontWeight.w800, height: 1.05, fontFamily: 'Georgia')),
            const SizedBox(height: 5),
            const Text('Made with passion. Served with love.', style: TextStyle(color: Color(0xFFEADCCD), fontSize: 14)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 500), alignment: .1), child: Text(width < 420 ? 'EXPLORE MENU  →' : 'EXPLORE OUR MENU  →')),
          ])),
          if (width >= 420) Icon(Icons.local_pizza, size: 56, color: PizzaPeteTheme.basil),
        ])),
      ]),
    ),
  );
  });
}
