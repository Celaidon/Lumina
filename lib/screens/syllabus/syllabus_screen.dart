import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

import '../../models/syllabus_models.dart';
import '../../secrets.dart';
import '../../theme/celadon_theme.dart';
import '../../widgets/notebook_background.dart';
import '../../widgets/screen_header.dart';
import 'syllabus_card.dart';

// Uses grokApiKey from secrets.dart (gitignored)

class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({super.key});

  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends State<SyllabusScreen> {
  final List<SyllabusSubject> _subjects = [];
  bool _isLoading = false;
  String? _error;

  // ── Pick file & parse with Gemini ───────────────────────────────────────
  Future<void> _addSyllabus() async {
    // 1. Get subject name and days
    final meta = await _showMetaDialog();
    if (meta == null) return;
    final subjectName = meta.$1;
    final days = meta.$2;

    // 2. Pick file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;

    setState(() { _isLoading = true; _error = null; });

    setState(() { _isLoading = true; _error = null; });

    try {
      // 3. Call Grok API (xAI — OpenAI-compatible)
      final isPdf = file.extension?.toLowerCase() == 'pdf';
      final base64Data = base64Encode(file.bytes!);

      const prompt =
          'You are a syllabus parser. Analyze the uploaded document and extract '
          'ALL chapters/topics/units from it.\n\n'
          'Return ONLY a valid JSON array, nothing else. Each element should be:\n'
          '{"title": "Chapter/Topic name", "description": "Brief 1-line summary"}\n\n'
          'Rules:\n'
          '- Extract every distinct chapter, unit, or major topic\n'
          '- Keep titles concise but descriptive\n'
          '- Order them in the logical study sequence\n'
          '- If you cannot parse the document, return: '
          '[{"title": "Could not parse", "description": "Please try a clearer image"}]\n\n'
          'Return ONLY the JSON array, no markdown, no explanation.';

      late String responseText;

      if (isPdf) {
        // PDF: text model (Grok vision does not accept raw PDF binaries)
        final body = json.encode({
          'model': 'grok-3-mini',
          'messages': [
            {
              'role': 'user',
              'content': '$prompt\n\n[PDF file: ${file.name}. Parse as syllabus, return JSON array only.]',
            },
          ],
          'temperature': 0,
        });
        final resp = await http.post(
          Uri.parse('https://api.x.ai/v1/chat/completions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $grokApiKey',
          },
          body: body,
        );
        if (resp.statusCode != 200) {
          throw Exception('Grok API error ${resp.statusCode}: ${resp.body}');
        }
        final decoded = json.decode(resp.body);
        responseText = (decoded['choices'][0]['message']['content'] as String).trim();
      } else {
        // Image: vision model with base64 inline
        final mimeType = 'image/${file.extension?.toLowerCase() ?? 'jpeg'}';
        final body = json.encode({
          'model': 'grok-2-vision-1212',
          'messages': [
            {
              'role': 'user',
              'content': [
                {'type': 'text', 'text': prompt},
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:$mimeType;base64,$base64Data',
                    'detail': 'high',
                  },
                },
              ],
            },
          ],
          'temperature': 0,
        });
        final resp = await http.post(
          Uri.parse('https://api.x.ai/v1/chat/completions'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $grokApiKey',
          },
          body: body,
        );
        if (resp.statusCode != 200) {
          throw Exception('Grok API error ${resp.statusCode}: ${resp.body}');
        }
        final decoded = json.decode(resp.body);
        responseText = (decoded['choices'][0]['message']['content'] as String).trim();
      }

      // Strip markdown fences if present
      var jsonStr = responseText;
      if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr
            .replaceAll(RegExp(r'^```[a-z]*\n?', multiLine: true), '')
            .replaceAll('```', '')
            .trim();
      }

      final List<dynamic> parsed = json.decode(jsonStr);
      final chapters = <SyllabusChapter>[];
      for (int i = 0; i < parsed.length; i++) {
        final ch = parsed[i];
        final dayAssignment = days > 0 ? ((i * days) ~/ parsed.length) + 1 : 1;
        chapters.add(SyllabusChapter(
          title: ch['title'] ?? 'Topic ${i + 1}',
          description: ch['description'] ?? '',
          assignedDay: dayAssignment.clamp(1, days),
        ));
      }

      const palette = [
        Color(0xFF7C9A7E), Color(0xFFD4956A), Color(0xFF6A8FA0),
        Color(0xFF9B8EA0), Color(0xFFA09B6A), Color(0xFFB07878),
        Color(0xFF8B7EC7), Color(0xFF5D9B9B),
      ];

      setState(() {
        _subjects.add(SyllabusSubject(
          name: subjectName,
          color: palette[_subjects.length % palette.length],
          totalDays: days,
          chapters: chapters,
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to parse: ${e.toString().length > 80 ? '${e.toString().substring(0, 80)}...' : e}';
      });
    }
  }

  // ── Meta dialog (subject name + days) ───────────────────────────────
  Future<(String, int)?> _showMetaDialog() async {
    final nameCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '30');
    return showDialog<(String, int)>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.ct.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('New Syllabus', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.ct.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              style: TextStyle(fontSize: 14, color: context.ct.textPrimary),
              decoration: InputDecoration(
                labelText: 'Subject Name',
                labelStyle: TextStyle(color: context.ct.textSecondary, fontSize: 13),
                filled: true, fillColor: context.ct.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.ct.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.ct.sage, width: 1.5)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: daysCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(fontSize: 14, color: context.ct.textPrimary),
              decoration: InputDecoration(
                labelText: 'Days to finish',
                labelStyle: TextStyle(color: context.ct.textSecondary, fontSize: 13),
                suffix: Text('days', style: TextStyle(fontSize: 12, color: context.ct.textSecondary)),
                filled: true, fillColor: context.ct.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.ct.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: context.ct.sage, width: 1.5)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: context.ct.textSecondary))),
          TextButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final days = int.tryParse(daysCtrl.text) ?? 30;
              if (name.isEmpty) return;
              Navigator.pop(ctx, (name, days.clamp(1, 365)));
            },
            child: Text('Pick File →', style: TextStyle(color: context.ct.sage, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    return Scaffold(
      backgroundColor: ct.bg,
      body: NotebookBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // ── Header
              const SliverToBoxAdapter(
                child: ScreenHeader(
                  eyebrow: 'SYLLABUS',
                  title: 'Roadmap',
                ),
              ),

              // ── Error banner
              if (_error != null)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ct.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD96060)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFD96060)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(fontSize: 11, color: Color(0xFFD96060)))),
                        GestureDetector(
                          onTap: () => setState(() => _error = null),
                          child: const Icon(Icons.close_rounded, size: 14, color: Color(0xFFD96060)),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Loading
              if (_isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: ct.sage)),
                          const SizedBox(height: 12),
                          Text('AI is reading your syllabus...', style: TextStyle(fontSize: 12, color: ct.textSecondary, fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                  ),
                ),

              // ── Empty state
              if (_subjects.isEmpty && !_isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
                    child: Column(
                      children: [
                        Icon(Icons.auto_stories_rounded, size: 52, color: ct.textSecondary.withAlpha(120)),
                        const SizedBox(height: 16),
                        Text(
                          'No syllabi yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ct.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Upload a syllabus PDF or image and\nAI will generate your study roadmap',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: ct.textSecondary, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: _isLoading ? null : _addSyllabus,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: ct.sage,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(color: ct.sage.withAlpha(60), blurRadius: 8, offset: const Offset(0, 3))],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.upload_file_rounded, size: 16, color: Colors.white),
                                SizedBox(width: 8),
                                Text('Upload Syllabus', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Subject roadmap cards
              if (_subjects.isNotEmpty) ...[
                // Add button row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 12, 24, 8),
                    child: Row(
                      children: [
                        Text(
                          '${_subjects.length} SUBJECT${_subjects.length > 1 ? 'S' : ''}',
                          style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: ct.textSecondary, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _isLoading ? null : _addSyllabus,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: ct.sageLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded, size: 12, color: ct.sage),
                                const SizedBox(width: 3),
                                Text('Add Syllabus', style: TextStyle(fontSize: 10, color: ct.sage, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Subject cards
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => SyllabusCard(
                      subject: _subjects[i],
                      onToggleChapter: (chIdx) {
                        setState(() => _subjects[i].chapters[chIdx].isDone = !_subjects[i].chapters[chIdx].isDone);
                      },
                      onDelete: () => setState(() => _subjects.removeAt(i)),
                    ),
                    childCount: _subjects.length,
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}
