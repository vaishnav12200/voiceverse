import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'tts_screen.dart';
import 'voice_record_screen.dart';
import 'history_screen.dart';
import '../providers/theme_provider.dart';
import '../widgets/animated_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    setState(() {
      _selectedTabIndex = index;
      _animationController.reset();
      _animationController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    return Scaffold(
      body: AnimatedBackground(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                  : [const Color(0xFF667EEA), const Color(0xFF764BA2)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Main content
                Center(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isMobile ? double.infinity : (isTablet ? 700 : 800),
                  ),
                  margin: EdgeInsets.all(isMobile ? 10 : 20),
                  padding: EdgeInsets.all(isMobile ? 15 : (isTablet ? 25 : 40)),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(isMobile ? 15 : 25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: isMobile ? 30 : 60,
                        offset: Offset(0, isMobile ? 10 : 20),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      _buildHeader(isMobile),
                      SizedBox(height: isMobile ? 15 : 30),
                      
                      // Tab Navigation
                      _buildTabNavigation(isMobile),
                      SizedBox(height: isMobile ? 15 : 25),
                      
                      // Tab Content
                      Expanded(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: _buildTabContent(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Theme Toggle Button
              _buildThemeToggle(themeProvider, isMobile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Column(
      children: [
        // Logo and Title Row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: isMobile ? 45 : 55,
              height: isMobile ? 45 : 55,
              padding: const EdgeInsets.all(4),
              child: Opacity(
                opacity: 0.9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 15),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.mic,
                        color: Theme.of(context).primaryColor,
                        size: isMobile ? 35 : 45,
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(width: isMobile ? 10 : 15),
            // Title
            Flexible(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ).createShader(bounds),
                child: Text(
                  'VoiceVerse',
                  style: TextStyle(
                    fontSize: isMobile ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 5 : 10),
        Text(
          'Transform your words into lifelike speech',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: isMobile ? 12 : 14,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTabNavigation(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 4 : 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? const Color(0xFFF8F9FA)
            : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 15),
      ),
      child: isMobile
          ? Column(
              children: [
                _buildTabButton(0, 'Text-to-Speech', '🔊', isMobile),
                SizedBox(height: 4),
                _buildTabButton(1, 'Voice Record', '🎤', isMobile),
                SizedBox(height: 4),
                _buildTabButton(2, 'History', '📋', isMobile),
              ],
            )
          : Row(
              children: [
                _buildTabButton(0, '📝', 'Text to Speech', isMobile),
                const SizedBox(width: 10),
                _buildTabButton(1, '🎤', 'Voice Record', isMobile),
                const SizedBox(width: 10),
                _buildTabButton(2, '📚', 'History', isMobile),
              ],
            ),
    );
  }

  Widget _buildTabButton(int index, String icon, String label, bool isMobile) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 10 : 12,
            horizontal: isMobile ? 8 : 20,
          ),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF667EEA).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: isMobile
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      icon,
                      style: TextStyle(fontSize: isMobile ? 20 : 18),
                    ),
                    SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Theme.of(context).textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.w600,
                        fontSize: isMobile ? 11 : 14,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      icon,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyMedium?.color,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return const TTSScreen();
      case 1:
        return const VoiceRecordScreen();
      case 2:
        return const HistoryScreen();
      default:
        return const TTSScreen();
    }
  }

  Widget _buildThemeToggle(ThemeProvider themeProvider, bool isMobile) {
    return Positioned(
      top: isMobile ? 10 : 20,
      right: isMobile ? 10 : 20,
      child: GestureDetector(
        onTap: () => themeProvider.toggleTheme(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: isMobile ? 40 : 50,
          height: isMobile ? 40 : 50,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: animation,
                child: child,
              );
            },
            child: Icon(
              themeProvider.isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
              key: ValueKey(themeProvider.isDarkMode),
              size: 24,
              color: themeProvider.isDarkMode
                  ? Colors.orange
                  : const Color(0xFF667EEA),
            ),
          ),
        ),
      ),
    );
  }
}
