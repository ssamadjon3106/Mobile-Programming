import 'package:flutter/material.dart';

/// 8 · Shared element.
///
/// The same `tag` on two routes makes Flutter fly the widget between them.
/// T12 adds a label that flies with the box and keeps the rounded corners
/// during the flight.
class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HeroDetail(
                    tag: 'box-$i',
                    titleTag: 'title-$i',
                    label: 'Box $i',
                    color: color,
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i', // 1.
                    // T12: the same ClipRRect on both routes, so the corners
                    // stay rounded for the whole flight.
                    child: ClipRRect(
                      borderRadius: radius,
                      child: ColoredBox(color: color),
                    ),
                  ),
                  // T12: a second Hero for the label. Material with a
                  // transparent type keeps the text style during the flight
                  // instead of showing the yellow-on-blue debug text.
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(
                          'Box $i',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.titleTag,
    required this.label,
    required this.color,
  });

  final String tag;
  final String titleTag;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: tag,
            child: ClipRRect(
              borderRadius: HeroDemo.radius,
              child: SizedBox(
                height: 300,
                width: double.infinity,
                child: ColoredBox(color: color), // 2.
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: titleTag,
              child: Material(
                type: MaterialType.transparency,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Same tag on two routes: Flutter flies the widget between them.',
            ),
          ),
        ],
      ),
    );
  }
}
