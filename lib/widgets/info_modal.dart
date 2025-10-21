import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class InfoHelper {
  // Extract keywords from text
  static String? extractKeywords(String text) {
    final trimmedText = text.trim();
    
    // If text is short (4 words or less), return it as is
    if (trimmedText.split(RegExp(r'\s+')).length <= 4 && trimmedText.length <= 50) {
      return trimmedText;
    }
    
    final stopWords = [
      'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
      'of', 'with', 'by', 'from', 'as', 'is', 'was', 'are', 'were'
    ];
    
    final words = trimmedText.split(RegExp(r'\s+'));
    
    // Look for capitalized names
    List<String> potentialName = [];
    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      if (word.isNotEmpty &&
          word[0] == word[0].toUpperCase() &&
          word[0] != word[0].toLowerCase() &&
          !stopWords.contains(word.toLowerCase()) &&
          word.length > 1) {
        potentialName.add(word);
        if (i + 1 < words.length &&
            words[i + 1].isNotEmpty &&
            words[i + 1][0] == words[i + 1][0].toUpperCase() &&
            words[i + 1][0] != words[i + 1][0].toLowerCase()) {
          continue;
        } else if (potentialName.isNotEmpty) {
          return potentialName.join(' ');
        }
      } else {
        potentialName = [];
      }
    }
    
    // Find keywords (non-stop words longer than 3 characters)
    final keywords = words.where((word) =>
        word.length > 3 &&
        !stopWords.contains(word.toLowerCase()) &&
        RegExp(r'^[a-zA-Z]+$').hasMatch(word)
    ).toList();
    
    if (keywords.length >= 2) {
      return keywords.take(2).join(' ');
    }
    
    return keywords.isNotEmpty ? keywords[0] : null;
  }
  
  // Generate text summary
  static Map<String, dynamic> generateSummary(String text) {
    final sentences = text.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).toList();
    final wordCount = text.split(RegExp(r'\s+')).length;
    final charCount = text.length;
    
    final summaryLength = sentences.length > 3 ? 3 : sentences.length;
    final summary = sentences.take(summaryLength).join('. ') + (summaryLength > 0 ? '.' : '');
    
    final importantWords = ['important', 'significant', 'main', 'key', 'essential', 'critical', 'major', 'primary'];
    final keyPoints = sentences.where((sentence) =>
        importantWords.any((word) => sentence.toLowerCase().contains(word))
    ).take(3).toList();
    
    return {
      'wordCount': wordCount,
      'charCount': charCount,
      'sentenceCount': sentences.length,
      'summary': summary,
      'keyPoints': keyPoints,
    };
  }
  
  // Fetch Wikipedia information
  static Future<Map<String, dynamic>> fetchWikipediaInfo(String keyword) async {
    try {
      // Try direct page summary
      var searchTerm = keyword.replaceAll(' ', '_');
      var response = await http.get(
        Uri.parse('https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(searchTerm)}'),
      );
      
      if (response.statusCode != 200) {
        // Try search API
        final searchResponse = await http.get(
          Uri.parse('https://en.wikipedia.org/w/api.php?action=opensearch&search=${Uri.encodeComponent(keyword)}&limit=1&format=json&origin=*'),
        );
        
        if (searchResponse.statusCode == 200) {
          final searchData = jsonDecode(searchResponse.body) as List;
          if (searchData.length > 1 && searchData[1] is List && (searchData[1] as List).isNotEmpty) {
            final articleTitle = searchData[1][0];
            response = await http.get(
              Uri.parse('https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(articleTitle)}'),
            );
          } else {
            throw Exception('No results found');
          }
        }
      }
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return {
          'success': true,
          'title': data['title'] ?? '',
          'extract': data['extract'] ?? '',
          'thumbnail': data['thumbnail']?['source'],
          'url': data['content_urls']?['desktop']?['page'],
        };
      } else {
        throw Exception('Information not found');
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}

// Info Modal Widget
class InfoModal extends StatelessWidget {
  final String text;
  final VoidCallback onClose;
  
  const InfoModal({
    super.key,
    required this.text,
    required this.onClose,
  });
  
  @override
  Widget build(BuildContext context) {
    final wordCount = text.split(RegExp(r'\s+')).length;
    final isLongText = wordCount > 30 || text.length > 200;
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 650, maxHeight: 600),
        padding: const EdgeInsets.all(35),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isLongText ? '📝 Text Summary' : 'ℹ️ Information',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF667EEA),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: isLongText
                    ? _buildSummaryContent(context)
                    : _buildWikipediaContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryContent(BuildContext context) {
    final summaryData = InfoHelper.generateSummary(text);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Statistics
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0x2638EF7D), Color(0x2611998E)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF11998E), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📊 Text Statistics:',
                style: TextStyle(
                  color: Color(0xFF11998E),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatBox(context, summaryData['wordCount'].toString(), 'Words', const Color(0xFF667EEA)),
                  _buildStatBox(context, summaryData['charCount'].toString(), 'Characters', const Color(0xFF11998E)),
                  _buildStatBox(context, summaryData['sentenceCount'].toString(), 'Sentences', const Color(0xFF764BA2)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // Summary
        const Text(
          '📋 Summary',
          style: TextStyle(
            color: Color(0xFF667EEA),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF667EEA), width: 1),
          ),
          child: Text(
            summaryData['summary'],
            style: const TextStyle(height: 2, fontSize: 15),
          ),
        ),
        
        // Key Points
        if ((summaryData['keyPoints'] as List).isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0x26667EEA), Color(0x2638EF7D)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF667EEA), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🔑 Key Points:',
                  style: TextStyle(
                    color: Color(0xFF667EEA),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                ...(summaryData['keyPoints'] as List).map((point) =>
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 16)),
                        Expanded(child: Text(point.toString().trim(), style: const TextStyle(height: 2))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        // Tip
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0x26FF9800), Color(0x26FFC107)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF9800), width: 1),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('💡 ', style: TextStyle(fontSize: 20)),
              Expanded(
                child: Text(
                  'This is an automatic summary based on the first few sentences and key points. For detailed analysis, consider using AI tools or manual summarization.',
                  style: TextStyle(height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildWikipediaContent(BuildContext context) {
    final keyword = InfoHelper.extractKeywords(text);
    if (keyword == null) {
      return const Center(child: Text('No keywords found'));
    }
    
    return FutureBuilder<Map<String, dynamic>>(
      future: InfoHelper.fetchWikipediaInfo(keyword),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (!snapshot.hasData || snapshot.data!['success'] != true) {
          return _buildErrorContent(context, keyword);
        }
        
        final data = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (data['thumbnail'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  data['thumbnail'],
                  width: 200,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 15),
            Text(
              data['title'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF667EEA),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              data['extract'],
              style: const TextStyle(height: 1.8, fontSize: 15),
            ),
            if (data['url'] != null) ...[
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // Open URL in browser
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Open: ${data['url']}')),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      child: Text(
                        '📖 Read full article on Wikipedia →',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
  
  Widget _buildErrorContent(BuildContext context, String keyword) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '❌ Could not fetch information about "$keyword"',
          style: const TextStyle(
            color: Color(0xFFF5576C),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 15),
        const Text('This might happen if:'),
        const SizedBox(height: 10),
        const Text('• The name or term is spelled differently'),
        const Text('• No Wikipedia article exists for this topic'),
        const Text('• Network connection issue'),
        const SizedBox(height: 20),
        const Text('🔍 Try searching on:'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildSearchButton('Google →', 'https://www.google.com/search?q=$keyword'),
            _buildSearchButton('Wikipedia Search →', 'https://en.wikipedia.org/wiki/Special:Search?search=$keyword'),
          ],
        ),
      ],
    );
  }
  
  Widget _buildStatBox(BuildContext context, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSearchButton(String label, String url) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Open URL
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
