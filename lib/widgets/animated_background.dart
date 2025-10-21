import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<FallingParticle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Create particles
    for (int i = 0; i < 30; i++) {
      _particles.add(FallingParticle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        speed: 0.002 + _random.nextDouble() * 0.005,
        size: 2.0 + _random.nextDouble() * 4.0,
        opacity: 0.1 + _random.nextDouble() * 0.4,
        color: _random.nextBool() 
            ? Colors.white 
            : Color.fromRGBO(102, 126, 234, _random.nextDouble()),
        shape: ParticleShape.values[_random.nextInt(ParticleShape.values.length)],
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: ParticlePainter(
                    particles: _particles,
                    animation: _controller.value,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

enum ParticleShape {
  circle,
  square,
  triangle,
  star,
}

class FallingParticle {
  double x;
  double y;
  final double speed;
  final double size;
  final double opacity;
  final Color color;
  final ParticleShape shape;

  FallingParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.color,
    required this.shape,
  });

  void update() {
    y += speed;
    if (y > 1.0) {
      y = -0.1;
      x = Random().nextDouble();
    }
  }
}

class ParticlePainter extends CustomPainter {
  final List<FallingParticle> particles;
  final double animation;

  ParticlePainter({
    required this.particles,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      particle.update();
      
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity)
        ..style = PaintingStyle.fill;

      final position = Offset(
        particle.x * size.width,
        particle.y * size.height,
      );

      switch (particle.shape) {
        case ParticleShape.circle:
          canvas.drawCircle(position, particle.size, paint);
          break;
        case ParticleShape.square:
          canvas.drawRect(
            Rect.fromCenter(
              center: position,
              width: particle.size * 2,
              height: particle.size * 2,
            ),
            paint,
          );
          break;
        case ParticleShape.triangle:
          final path = Path();
          path.moveTo(position.dx, position.dy - particle.size);
          path.lineTo(position.dx - particle.size, position.dy + particle.size);
          path.lineTo(position.dx + particle.size, position.dy + particle.size);
          path.close();
          canvas.drawPath(path, paint);
          break;
        case ParticleShape.star:
          _drawStar(canvas, position, particle.size, paint);
          break;
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final double outerRadius = size;
    final double innerRadius = size * 0.4;
    final int points = 5;

    for (int i = 0; i < points * 2; i++) {
      final double radius = i.isEven ? outerRadius : innerRadius;
      final double angle = (i * pi / points) - pi / 2;
      final double x = center.dx + radius * cos(angle);
      final double y = center.dy + radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}
