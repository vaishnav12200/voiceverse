import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import '../providers/tts_provider.dart';
import '../providers/history_provider.dart';
import '../widgets/info_modal.dart';

class TTSScreen extends StatefulWidget {
  const TTSScreen({super.key});

  @override
  State<TTSScreen> createState() => _TTSScreenState();
}

class _TTSScreenState extends State<TTSScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  late AnimationController _statusAnimationController;
  
  int _wordCount = 0;
  int _charCount = 0;
  int _readTime = 0;
  bool _showInfoButton = false;
  String _infoButtonText = '';
  
  String _selectedVoice = 'en-US';
  double _selectedRate = 1.0;
  double _selectedPitch = 1.0;
  
  final List<Map<String, String>> _voices = [
    {'code': 'en-US', 'name': 'English (US)'},
    {'code': 'en-GB', 'name': 'English (UK)'},
    {'code': 'en-AU', 'name': 'English (Australia)'},
    {'code': 'en-CA', 'name': 'English (Canada)'},
    {'code': 'en-IN', 'name': 'English (India)'},
    {'code': 'es-ES', 'name': 'Spanish (Spain)'},
    {'code': 'es-MX', 'name': 'Spanish (Mexico)'},
    {'code': 'es-AR', 'name': 'Spanish (Argentina)'},
    {'code': 'fr-FR', 'name': 'French (France)'},
    {'code': 'fr-CA', 'name': 'French (Canada)'},
    {'code': 'de-DE', 'name': 'German'},
    {'code': 'it-IT', 'name': 'Italian'},
    {'code': 'pt-PT', 'name': 'Portuguese (Portugal)'},
    {'code': 'pt-BR', 'name': 'Portuguese (Brazil)'},
    {'code': 'hi-IN', 'name': 'Hindi'},
    {'code': 'zh-CN', 'name': 'Chinese (Simplified)'},
    {'code': 'zh-TW', 'name': 'Chinese (Traditional)'},
    {'code': 'ja-JP', 'name': 'Japanese'},
    {'code': 'ko-KR', 'name': 'Korean'},
    {'code': 'ar-SA', 'name': 'Arabic'},
    {'code': 'ru-RU', 'name': 'Russian'},
    {'code': 'nl-NL', 'name': 'Dutch'},
    {'code': 'pl-PL', 'name': 'Polish'},
    {'code': 'tr-TR', 'name': 'Turkish'},
    {'code': 'sv-SE', 'name': 'Swedish'},
    {'code': 'da-DK', 'name': 'Danish'},
    {'code': 'no-NO', 'name': 'Norwegian'},
    {'code': 'fi-FI', 'name': 'Finnish'},
    {'code': 'cs-CZ', 'name': 'Czech'},
    {'code': 'el-GR', 'name': 'Greek'},
    {'code': 'he-IL', 'name': 'Hebrew'},
    {'code': 'th-TH', 'name': 'Thai'},
    {'code': 'vi-VN', 'name': 'Vietnamese'},
    {'code': 'id-ID', 'name': 'Indonesian'},
    {'code': 'ms-MY', 'name': 'Malay'},
    {'code': 'ta-IN', 'name': 'Tamil'},
    {'code': 'te-IN', 'name': 'Telugu'},
    {'code': 'bn-IN', 'name': 'Bengali'},
    {'code': 'mr-IN', 'name': 'Marathi'},
    {'code': 'gu-IN', 'name': 'Gujarati'},
    {'code': 'kn-IN', 'name': 'Kannada'},
    {'code': 'ml-IN', 'name': 'Malayalam'},
    {'code': 'pa-IN', 'name': 'Punjabi'},
    {'code': 'ur-PK', 'name': 'Urdu'},
  ];

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateTextStats);
    _statusAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _textController.dispose();
    _statusAnimationController.dispose();
    super.dispose();
  }

  void _updateTextStats() {
    setState(() {
      final text = _textController.text.trim();
      _charCount = text.length;
      _wordCount = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
      _readTime = (_wordCount / 200).ceil(); // Average reading speed
      
      // Update info button visibility
      _checkForInfoButton();
    });
  }
  
  void _checkForInfoButton() {
    final text = _textController.text.trim();
    if (text.length > 2) {
      if (_wordCount > 30 || text.length > 200) {
        setState(() {
          _showInfoButton = true;
          _infoButtonText = '📝 Want a summary of this text?';
        });
      } else {
        final keyword = InfoHelper.extractKeywords(text);
        if (keyword != null) {
          setState(() {
            _showInfoButton = true;
            _infoButtonText = 'ℹ️ Want more information about "$keyword"?';
          });
        } else {
          setState(() => _showInfoButton = false);
        }
      }
    } else {
      setState(() => _showInfoButton = false);
    }
  }
  
  void _showInfoModal() {
    showDialog(
      context: context,
      builder: (context) => InfoModal(
        text: _textController.text,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  void _transformText(String type) {
    final text = _textController.text;
    switch (type) {
      case 'upper':
        _textController.text = text.toUpperCase();
        break;
      case 'lower':
        _textController.text = text.toLowerCase();
        break;
      case 'title':
        _textController.text = _toTitleCase(text);
        break;
    }
  }

  String _toTitleCase(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  void _clearText() {
    _textController.clear();
  }

  void _copyText() {
    Clipboard.setData(ClipboardData(text: _textController.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Text copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // File upload methods
  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;
        final extension = file.extension?.toLowerCase();

        if (bytes != null) {
          String extractedText = '';
          
          if (extension == 'pdf') {
            extractedText = await _extractTextFromPdf(bytes);
          } else if (extension == 'txt') {
            extractedText = String.fromCharCodes(bytes);
          } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
            _showImageUploadNotice();
            return;
          }

          if (extractedText.isNotEmpty) {
            setState(() {
              _textController.text = extractedText;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Text extracted from ${file.name}!'),
                duration: const Duration(seconds: 3),
                backgroundColor: const Color(0xFF38EF7D),
              ),
            );
          } else {
            _showError('No text found in the file');
          }
        }
      }
    } catch (e) {
      _showError('Error reading file: $e');
    }
  }

  Future<String> _extractTextFromPdf(Uint8List bytes) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      String text = '';
      
      for (int i = 0; i < document.pages.count; i++) {
        final PdfTextExtractor extractor = PdfTextExtractor(document);
        final String pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        text += pageText + '\n\n';
      }
      
      document.dispose();
      return text.trim();
    } catch (e) {
      _showError('Error extracting PDF text: $e');
      return '';
    }
  }

  void _showImageUploadNotice() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📷 Image OCR'),
        content: const Text(
          'Image text recognition (OCR) requires native mobile/desktop platforms. '
          'For web applications, please use PDF or text files.\n\n'
          'Tip: You can convert images with text to PDF first!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFF5576C),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Download text as file
  void _downloadText() {
    if (_textController.text.isEmpty) {
      _showError('No text to download!');
      return;
    }

    try {
      final text = _textController.text;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'voiceverse_text_$timestamp.txt';
      
      // Create a blob and download link
      final bytes = Uint8List.fromList(text.codeUnits);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      
      html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      
      html.Url.revokeObjectUrl(url);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Text downloaded as $filename'),
          backgroundColor: const Color(0xFF38EF7D),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      _showError('Error downloading text: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ttsProvider = context.watch<TTSProvider>();
    final historyProvider = context.read<HistoryProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Textarea with stats
          _buildTextArea(isMobile),
          SizedBox(height: isMobile ? 10 : 15),

          // Text Enhancement Tools
          _buildTextTools(isMobile),
          SizedBox(height: isMobile ? 15 : 20),

          // Voice Controls
          _buildControls(isMobile),
          SizedBox(height: isMobile ? 15 : 20),

          // Action Buttons
          _buildActionButtons(ttsProvider, historyProvider, isMobile),
          
          // Info Button
          if (_showInfoButton) ...[
            SizedBox(height: isMobile ? 10 : 15),
            _buildInfoButton(),
          ],
          
          // Speaking Status
          if (ttsProvider.isSpeaking) ...[
            SizedBox(height: isMobile ? 10 : 15),
            _buildSpeakingStatus(),
          ],
        ],
      ),
    );
  }

  Widget _buildTextArea(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFE0E0E0),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            color: Theme.of(context).cardColor,
          ),
          child: TextField(
            controller: _textController,
            maxLines: isMobile ? 4 : 6,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: isMobile ? 14 : 16,
            ),
            decoration: InputDecoration(
              hintText: 'Type or paste your text here... ✨',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(isMobile ? 12 : 15),
            ),
          ),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        // Text Stats and Upload Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  Text(
                    '$_wordCount words',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: isMobile ? 11 : 12,
                        ),
                  ),
                  Text(' • ', style: TextStyle(fontSize: isMobile ? 10 : 12)),
                  Text(
                    '$_charCount characters',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: isMobile ? 11 : 12,
                        ),
                  ),
                  Text(' • ', style: TextStyle(fontSize: isMobile ? 10 : 12)),
                  Text(
                    '$_readTime min read',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: isMobile ? 11 : 12,
                        ),
                  ),
                ],
              ),
            ),
            // File Upload Button
            InkWell(
              onTap: _pickFile,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 8 : 12,
                  vertical: isMobile ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.upload_file,
                      size: isMobile ? 16 : 18,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4),
                    Text(
                      isMobile ? 'Upload' : '📄 Upload File',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isMobile ? 11 : 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextTools(bool isMobile) {
    return Wrap(
      spacing: isMobile ? 6 : 8,
      runSpacing: isMobile ? 6 : 8,
      children: [
        _buildToolButton('AA', 'Uppercase', () => _transformText('upper'), isMobile),
        _buildToolButton('aa', 'Lowercase', () => _transformText('lower'), isMobile),
        _buildToolButton('Aa', 'Title Case', () => _transformText('title'), isMobile),
        _buildToolButton('🗑️', 'Clear', _clearText, isMobile),
        _buildToolButton('📋', 'Copy', _copyText, isMobile),
      ],
    );
  }

  Widget _buildToolButton(String label, String tooltip, VoidCallback onPressed, bool isMobile) {
    final buttonSize = isMobile ? 40.0 : 45.0;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
        child: Container(
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
            borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            color: Theme.of(context).cardColor,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(bool isMobile) {
    return Column(
      children: [
        isMobile
            ? Column(
                children: [
                  _buildVoiceControl(isMobile),
                  SizedBox(height: isMobile ? 10 : 15),
                  _buildRateControl(isMobile),
                  SizedBox(height: isMobile ? 10 : 15),
                  _buildPitchControl(isMobile),
                ],
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildVoiceControl(isMobile)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildRateControl(isMobile)),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _buildPitchControl(isMobile),
                ],
              ),
      ],
    );
  }

  Widget _buildVoiceControl(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🎭 Voice Language',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 13 : 14,
              ),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
            borderRadius: BorderRadius.circular(10),
            color: Theme.of(context).cardColor,
          ),
          child: DropdownButton<String>(
            value: _selectedVoice,
            isExpanded: true,
            underline: const SizedBox(),
            style: Theme.of(context).textTheme.bodyLarge,
            dropdownColor: Theme.of(context).cardColor,
            items: _voices.map((voice) {
              return DropdownMenuItem(
                value: voice['code'],
                child: Text(
                  voice['name']!,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedVoice = value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRateControl(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '⚡ Speed',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 13 : 14,
              ),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
            borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            color: Theme.of(context).cardColor,
          ),
          child: DropdownButton<double>(
            value: _selectedRate,
            isExpanded: true,
            underline: const SizedBox(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: isMobile ? 13 : 14,
            ),
            dropdownColor: Theme.of(context).cardColor,
            items: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((rate) {
              return DropdownMenuItem(
                value: rate,
                child: Text(
                  '${rate}x',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedRate = value);
                context.read<TTSProvider>().setRate(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPitchControl(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🎵 Pitch',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 13 : 14,
              ),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
            borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            color: Theme.of(context).cardColor,
          ),
          child: DropdownButton<double>(
            value: _selectedPitch,
            isExpanded: true,
            underline: const SizedBox(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: isMobile ? 13 : 14,
            ),
            dropdownColor: Theme.of(context).cardColor,
            items: [
              DropdownMenuItem(
                value: 0.5,
                child: Text(
                  'Low',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: 1.0,
                child: Text(
                  'Normal',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: 1.5,
                child: Text(
                  'High',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ),
              DropdownMenuItem(
                value: 2.0,
                child: Text(
                  'Very High',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 13 : 14,
                  ),
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedPitch = value);
                context.read<TTSProvider>().setPitch(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(TTSProvider ttsProvider, HistoryProvider historyProvider, bool isMobile) {
    return isMobile
        ? Column(
            children: [
              _buildGradientButton(
                label: 'Speak',
                icon: '▶',
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                onPressed: ttsProvider.isSpeaking
                    ? null
                    : () async {
                        if (_textController.text.isNotEmpty) {
                          await ttsProvider.speak(_textController.text);
                          await historyProvider.addItem(_textController.text, 'TTS');
                        }
                      },
                isMobile: isMobile,
              ),
              SizedBox(height: isMobile ? 8 : 10),
              Row(
                children: [
                  Expanded(
                    child: _buildGradientButton(
                      label: 'Stop',
                      icon: '⏹',
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF093FB), Color(0xFFF5576C)],
                      ),
                      onPressed: !ttsProvider.isSpeaking ? null : () => ttsProvider.stop(),
                      isMobile: isMobile,
                    ),
                  ),
                  SizedBox(width: isMobile ? 8 : 10),
                  Expanded(
                    child: _buildGradientButton(
                      label: 'Download',
                      icon: '💾',
                      gradient: const LinearGradient(
                        colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                      ),
                      onPressed: _textController.text.isEmpty ? null : _downloadText,
                      isMobile: isMobile,
                    ),
                  ),
                ],
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: _buildGradientButton(
                  label: 'Speak',
                  icon: '▶',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  onPressed: ttsProvider.isSpeaking
                      ? null
                      : () async {
                          if (_textController.text.isNotEmpty) {
                            await ttsProvider.speak(_textController.text);
                            await historyProvider.addItem(_textController.text, 'TTS');
                          }
                        },
                  isMobile: isMobile,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildGradientButton(
                  label: 'Stop',
                  icon: '⏹',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF093FB), Color(0xFFF5576C)],
                  ),
                  onPressed: !ttsProvider.isSpeaking ? null : () => ttsProvider.stop(),
                  isMobile: isMobile,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildGradientButton(
                  label: 'Download',
                  icon: '💾',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                  ),
                  onPressed: _textController.text.isEmpty ? null : _downloadText,
                  isMobile: isMobile,
                ),
              ),
            ],
          );
  }

  Widget _buildGradientButton({
    required String label,
    required String icon,
    required Gradient gradient,
    required VoidCallback? onPressed,
    required bool isMobile,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: onPressed != null ? gradient : null,
        color: onPressed == null ? Colors.grey.shade300 : null,
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: const Color(0xFF667EEA).withOpacity(0.4),
                  blurRadius: isMobile ? 8 : 10,
                  offset: Offset(0, isMobile ? 3 : 5),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  icon,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: onPressed != null ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeakingStatus() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB), Color(0xFFE3F2FD)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: _statusAnimationController,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF1976D2), width: 3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Color(0xFF1976D2),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Speaking...',
            style: TextStyle(
              color: Color(0xFF1976D2),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF11998E).withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showInfoModal,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Text(
              _infoButtonText,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
