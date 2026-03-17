import 'package:flutter/material.dart';

class SopLoader extends StatefulWidget {
  const SopLoader({super.key});

  @override
  State<SopLoader> createState() => _SopLoaderState();
}

class _SopLoaderState extends State<SopLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true); // Animation en boucle (aller-retour)

    _animation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = const Color(0xFF673AB7); // Ton Deep Purple signature

    return Center(
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Halo lumineux derrière l'icône
              Container(
                width: 60 * _animation.value,
                height: 60 * _animation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.1), // Syntaxe 2026
                ),
              ),
              // L'icône principale qui pulse
              Transform.scale(
                scale: _animation.value,
                child: Icon(Icons.school_rounded, color: color, size: 40),
              ),
            ],
          );
        },
      ),
    );
  }
}