
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: AnimationHome(),
  ));
}

class AnimationHome extends StatefulWidget {
  const AnimationHome({super.key});

  @override
  State<AnimationHome> createState() => _AnimationHomeState();
}

class _AnimationHomeState extends State<AnimationHome> {
  int selectedPart = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Animations'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 1;
                  });
                },
                child: const Text('Part A'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 2;
                  });
                },
                child: const Text('Part B'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    selectedPart = 3;
                  });
                },
                child: const Text('Part C'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: selectedPart == 1
                ? const ResizeBox()
                : selectedPart == 2
                    ? const SpinLogo()
                    : const GalleryPage(),
          ),
        ],
      ),
    );
  }
}

// PART A: IMPLICIT ANIMATION

class ResizeBox extends StatefulWidget {
  const ResizeBox({super.key});

  @override
  State<ResizeBox> createState() => _ResizeBoxState();
}

class _ResizeBoxState extends State<ResizeBox> {
  bool _big = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _big = !_big;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          width: _big ? 200 : 100,
          height: _big ? 200 : 100,
          decoration: BoxDecoration(
            color: _big ? Colors.orange : Colors.blue,
            borderRadius: BorderRadius.circular(_big ? 40 : 8),
          ),
        ),
      ),
    );
  }
}

// PART B: EXPLICIT ANIMATION

class SpinLogo extends StatefulWidget {
  const SpinLogo({super.key});

  @override
  State<SpinLogo> createState() => _SpinLogoState();
}

class _SpinLogoState extends State<SpinLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return Transform.rotate(
            angle: _ctrl.value * 2 * math.pi,
            child: child,
          );
        },
        child: const FlutterLogo(size: 100),
      ),
    );
  }
}

// PART C: HERO TRANSITION

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery'),
      ),
      body: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Hero(
              tag: 'item-' + index.toString(),
              child: CircleAvatar(
                backgroundColor: Colors.primaries[index],
                child: const Icon(
                  Icons.star,
                  color: Colors.white,
                ),
              ),
            ),
            title: Text('Item ' + (index + 1).toString()),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPage(index: index),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final int index;

  const DetailPage({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Item ' + (index + 1).toString()),
      ),
      body: Center(
        child: Hero(
          tag: 'item-' + index.toString(),
          child: CircleAvatar(
            radius: 90,
            backgroundColor: Colors.primaries[index],
            child: const Icon(
              Icons.star,
              size: 90,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
