import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/stt_provider.dart';
import '../providers/history_provider.dart';

class VoiceRecordScreen extends StatefulWidget {
  const VoiceRecordScreen({super.key});

  @override
  State<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

class _VoiceRecordScreenState extends State<VoiceRecordScreen> 
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _ringController;
  late Animation<double> _scaleAnimation;
  
  String _selectedLanguage = 'en-US';
  final List<Map<String, String>> _languages = [
    {'code': 'en-US', 'name': '🇺🇸 English (US)'},
    {'code': 'en-GB', 'name': '🇬🇧 English (UK)'},
    {'code': 'en-AU', 'name': '🇦🇺 English (Australia)'},
    {'code': 'en-CA', 'name': '🇨🇦 English (Canada)'},
    {'code': 'en-IN', 'name': '🇮🇳 English (India)'},
    {'code': 'es-ES', 'name': '🇪🇸 Spanish (Spain)'},
    {'code': 'es-MX', 'name': '🇲🇽 Spanish (Mexico)'},
    {'code': 'es-AR', 'name': '🇦🇷 Spanish (Argentina)'},
    {'code': 'fr-FR', 'name': '🇫🇷 French (France)'},
    {'code': 'fr-CA', 'name': '🇨🇦 French (Canada)'},
    {'code': 'de-DE', 'name': '🇩🇪 German'},
    {'code': 'it-IT', 'name': '🇮🇹 Italian'},
    {'code': 'pt-PT', 'name': '🇵🇹 Portuguese (Portugal)'},
    {'code': 'pt-BR', 'name': '🇧🇷 Portuguese (Brazil)'},
    {'code': 'hi-IN', 'name': '🇮🇳 Hindi'},
    {'code': 'zh-CN', 'name': '🇨🇳 Chinese (Simplified)'},
    {'code': 'zh-TW', 'name': '🇹🇼 Chinese (Traditional)'},
    {'code': 'ja-JP', 'name': '🇯🇵 Japanese'},
    {'code': 'ko-KR', 'name': '🇰🇷 Korean'},
    {'code': 'ar-SA', 'name': '🇸🇦 Arabic'},
    {'code': 'ru-RU', 'name': '🇷🇺 Russian'},
    {'code': 'nl-NL', 'name': '🇳🇱 Dutch'},
    {'code': 'pl-PL', 'name': '🇵🇱 Polish'},
    {'code': 'tr-TR', 'name': '🇹🇷 Turkish'},
    {'code': 'sv-SE', 'name': '🇸🇪 Swedish'},
    {'code': 'da-DK', 'name': '🇩🇰 Danish'},
    {'code': 'no-NO', 'name': '🇳🇴 Norwegian'},
    {'code': 'fi-FI', 'name': '🇫🇮 Finnish'},
    {'code': 'cs-CZ', 'name': '🇨🇿 Czech'},
    {'code': 'el-GR', 'name': '🇬🇷 Greek'},
    {'code': 'he-IL', 'name': '🇮🇱 Hebrew'},
    {'code': 'th-TH', 'name': '🇹🇭 Thai'},
    {'code': 'vi-VN', 'name': '🇻🇳 Vietnamese'},
    {'code': 'id-ID', 'name': '🇮🇩 Indonesian'},
    {'code': 'ms-MY', 'name': '🇲🇾 Malay'},
    {'code': 'ta-IN', 'name': '🇮🇳 Tamil'},
    {'code': 'te-IN', 'name': '🇮🇳 Telugu'},
    {'code': 'bn-IN', 'name': '🇮🇳 Bengali'},
    {'code': 'mr-IN', 'name': '🇮🇳 Marathi'},
    {'code': 'gu-IN', 'name': '🇮🇳 Gujarati'},
    {'code': 'kn-IN', 'name': '🇮🇳 Kannada'},
    {'code': 'ml-IN', 'name': '🇮🇳 Malayalam'},
    {'code': 'pa-IN', 'name': '🇮🇳 Punjabi'},
    {'code': 'ur-PK', 'name': '🇵🇰 Urdu'},
  ];

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for recording circle
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    // Ring pulse animation
    _ringController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  void _toggleRecording(STTProvider sttProvider, HistoryProvider historyProvider) async {
    if (sttProvider.isListening) {
      await sttProvider.stopListening();
      _pulseController.stop();
      _ringController.stop();
      
      if (sttProvider.recognizedText.isNotEmpty) {
        await historyProvider.addItem(
          sttProvider.recognizedText,
          'Voice'
        );
      }
    } else {
      await sttProvider.startListening();
      _pulseController.repeat(reverse: true);
      _ringController.repeat();
    }
  }

  void _useTranscription(String text) {
    // Navigate back to TTS tab with the transcribed text
    // This would need to be implemented with a state management solution
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Text ready to use in Text to Speech!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _copyTranscript(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transcription copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sttProvider = context.watch<STTProvider>();
    final historyProvider = context.read<HistoryProvider>();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        child: Column(
          children: [
            // Recording Animation
            _buildRecordAnimation(sttProvider),
            const SizedBox(height: 30),
            
            // Title and Subtitle
            Text(
              'Voice to Text',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Click the button and start speaking',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 25),
            
            // Record Button
            _buildRecordButton(sttProvider, historyProvider),
            const SizedBox(height: 25),
            
            // Language Selector
            _buildLanguageSelector(),
            const SizedBox(height: 20),
            
            // Transcription Display
            _buildTranscription(sttProvider),
            
            // Use Text Button
            if (sttProvider.recognizedText.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildActionButtons(sttProvider),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecordAnimation(STTProvider sttProvider) {
    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings
          if (sttProvider.isListening) ...[
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, child) {
                return _buildPulseRing(_ringController.value, 0);
              },
            ),
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, child) {
                return _buildPulseRing(_ringController.value, 0.5);
              },
            ),
          ],
          
          // Main circle
          AnimatedBuilder(
            animation: sttProvider.isListening ? _scaleAnimation : const AlwaysStoppedAnimation(1.0),
            builder: (context, child) {
              return Transform.scale(
                scale: sttProvider.isListening ? _scaleAnimation.value : 1.0,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF667EEA).withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mic,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPulseRing(double value, double delay) {
    final delayedValue = (value - delay) % 1.0;
    final opacity = delayedValue < 0.7 ? (0.7 - delayedValue) : 0.0;
    final scale = 1.0 + (delayedValue * 0.5);
    
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF667EEA),
              width: 3,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecordButton(STTProvider sttProvider, HistoryProvider historyProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: sttProvider.isListening
            ? const LinearGradient(
                colors: [Color(0xFFF5576C), Color(0xFFF093FB)],
              )
            : const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: (sttProvider.isListening 
                ? const Color(0xFFF5576C) 
                : const Color(0xFF667EEA)).withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _toggleRecording(sttProvider, historyProvider),
          borderRadius: BorderRadius.circular(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 35),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🎤',
                  style: TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  sttProvider.isListening ? 'Stop Recording' : 'Start Recording',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🌍 Language',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).cardColor,
            ),
            child: DropdownButton<String>(
              value: _selectedLanguage,
              isExpanded: true,
              underline: const SizedBox(),
              items: _languages.map((lang) {
                return DropdownMenuItem(
                  value: lang['code'],
                  child: Text(lang['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscription(STTProvider sttProvider) {
    final hasText = sttProvider.recognizedText.isNotEmpty;
    final isListening = sttProvider.isListening;
    
    return Container(
      constraints: const BoxConstraints(
        minHeight: 200,
        maxHeight: 400,
      ),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: hasText
            ? const Color(0xFF667EEA).withOpacity(0.05)
            : Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFF8F9FA)
                : const Color(0xFF2A2A2A),
        border: Border.all(
          color: isListening 
              ? const Color(0xFF667EEA)
              : (hasText ? const Color(0xFF11998E) : const Color(0xFFE0E0E0)),
          width: isListening ? 3 : 2,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: isListening 
            ? [
                BoxShadow(
                  color: const Color(0xFF667EEA).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status indicator
          Row(
            children: [
              if (isListening) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF667EEA),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Listening...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF667EEA),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else if (hasText) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF11998E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Transcription Complete',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF11998E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else ...[
                Text(
                  'Ready to Record',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 15),
          const Divider(),
          const SizedBox(height: 15),
          // Transcription text area
          Expanded(
            child: hasText || isListening
                ? SingleChildScrollView(
                    child: SelectableText(
                      hasText ? sttProvider.recognizedText : 'Start speaking...',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.8,
                        fontSize: 16,
                        color: hasText 
                            ? Theme.of(context).textTheme.bodyLarge?.color
                            : Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                      ),
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mic_none,
                          size: 48,
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.3),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Your transcribed text will appear here...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Click the microphone button to start',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(STTProvider sttProvider) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            label: 'Copy',
            icon: '📋',
            gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
            onPressed: () => _copyTranscript(sttProvider.recognizedText),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildActionButton(
            label: 'Use Text',
            icon: '✅',
            gradient: const LinearGradient(
              colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
            ),
            onPressed: () => _useTranscription(sttProvider.recognizedText),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required String icon,
    required Gradient gradient,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  icon,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
