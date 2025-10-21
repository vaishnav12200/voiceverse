import 'package:flutter/material.dart';
import 'dart:async';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _micController;
  late AnimationController _waveController;
  late AnimationController _dotsController;
  late AnimationController _fadeController;
  
  late Animation<double> _micPulse;
  late Animation<double> _micFloat;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();
    
    // Mic pulse and float animation
    _micController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _micPulse = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _micController, curve: Curves.easeInOut),
    );
    
    _micFloat = Tween<double>(begin: 0.0, end: -20.0).animate(
      CurvedAnimation(parent: _micController, curve: Curves.easeInOut),
    );
    
    // Sound wave animation
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat();
    
    // Loading dots animation
    _dotsController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat();
    
    // Fade out animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    // Navigate after 2.5 seconds
    Timer(const Duration(milliseconds: 2500), () {
      _fadeController.forward().then((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _micController.dispose();
    _waveController.dispose();
    _dotsController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _fadeOut,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeOut.value,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mic Container with animation
                    _buildMicContainer(),
                    const SizedBox(height: 30),
                    // Animated Title
                    _buildAnimatedTitle(),
                    const SizedBox(height: 20),
                    // Loading Dots
                    _buildLoadingDots(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMicContainer() {
    return AnimatedBuilder(
      animation: Listenable.merge([_micController, _waveController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _micFloat.value),
          child: Transform.scale(
            scale: _micPulse.value,
            child: SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Sound waves
                  Positioned.fill(
                    child: _buildSoundWaves(),
                  ),
                  // Mic icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: const Icon(
                      Icons.mic,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSoundWaves() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final delay = index * 0.1;
        return AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            final value = (_waveController.value - delay) % 1.0;
            final height = 20.0 + (20.0 * (1 - (value - 0.5).abs() * 2));
            return Container(
              width: 4,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildAnimatedTitle() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.white, Colors.white70],
          ).createShader(bounds),
          child: const Text(
            '🎙️ Advanced Text to Speech',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Transform your words into lifelike speech',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _dotsController,
          builder: (context, child) {
            final delay = index * 0.16;
            final value = (_dotsController.value - delay) % 1.0;
            double scale = 0.0;
            if (value <= 0.4) {
              scale = value / 0.4;
            } else if (value <= 0.8) {
              scale = 1.0;
            } else {
              scale = (1.0 - value) / 0.2;
            }
            return Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              transform: Matrix4.identity()..scale(scale),
            );
          },
        );
      }),
    );
  }
}
