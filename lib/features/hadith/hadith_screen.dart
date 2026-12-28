import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_provider.dart';
import '../../core/services/hadith_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import 'hadith_list_ad.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  String _selectedBook = 'bukhari';
  int _page = 1;
  bool _loading = false;
  bool _showBookmarksOnly = false;
  String _query = '';
  List<HadithItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  String? _lang;
  String? _note;
  int _request = 0;

  Future<void> _load() async {
    final request = ++_request;
    setState(() => _loading = true);
    final p = context.read<AppProvider>();
    final prefs = await SharedPreferences.getInstance();
    _lang ??= prefs.getString('hadith_lang') ?? p.settings.languageCode;
    final res = await p.hadithService
        .fetchBookPage(bookId: _selectedBook, page: _page, languageCode: _lang!);
    if (mounted && request == _request) {
      setState(() {
        _items = res.items;
        _note = res.offline
            ? 'Could not load this book. Check your internet. Showing saved hadiths.'
            : res.usedEnglish
                ? 'This book has no translation in this language yet. Showing English.'
                : null;
        _loading = false;
      });
    }
  }

  Future<void> _changeLanguage(String code) async {
    setState(() => _lang = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('hadith_lang', code);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final filtered = _items.where((h) {
      if (_showBookmarksOnly && !p.bookmarks.contains(h.id)) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return h.arabic.contains(_query) ||
          h.translation.toLowerCase().contains(q) ||
          h.bookName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Hadith Collection (10,000+)',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bookmarks',
                    onPressed: () =>
                        setState(() => _showBookmarksOnly = !_showBookmarksOnly),
                    icon: Icon(
                      _showBookmarksOnly
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppTheme.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.translate_rounded, size: 18, color: AppTheme.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: AppConstants.supportedLanguages.containsKey(_lang) ? _lang : 'en',
                      items: AppConstants.supportedLanguages.entries
                          .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(HadithService.editionCodes.containsKey(e.key)
                                    ? e.value
                                    : '${e.value} (not available yet)'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) _changeLanguage(v);
                      },
                    ),
                  ),
                ],
              ),
              if (_note != null) Text(_note!, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search Arabic or translation...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: AppConstants.hadithBooks.map((b) {
                    final sel = b['id'] == _selectedBook;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(b['name']!, style: const TextStyle(fontSize: 12)),
                        selected: sel,
                        onSelected: (_) {
                          setState(() {
                            _selectedBook = b['id']!;
                            _page = 1;
                          });
                          _load();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) {
                    final Widget card = Builder(builder: (_) {
                    final h = filtered[idx];
                    final isSaved = p.bookmarks.contains(h.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${h.bookName} #${h.number}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.gold,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(
                                    isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 18,
                                    color: AppTheme.gold,
                                  ),
                                  onPressed: () => p.toggleBookmark(h.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy_rounded, size: 18),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(
                                        text: '''${h.arabic}

${h.translation}
— ${h.bookName} #${h.number}'''));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Hadith copied')),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share_rounded, size: 18),
                                  onPressed: () => Share.share(
                                    '''${h.arabic}

${h.translation}
— ${h.bookName} #${h.number}''',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              h.arabic,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.amiri(
                                fontSize: 20,
                                height: 1.8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              h.translation,
                              textDirection: _note == null &&
                                      AppConstants.rtlLanguages.contains(_lang)
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: const TextStyle(fontSize: 13.5, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    );
                    });
                    // One ad after every 5 hadiths
                    if ((idx + 1) % 5 != 0) return card;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [card, HadithListAd(key: ValueKey(filtered[idx].id))],
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _page > 1
                    ? () {
                        setState(() => _page--);
                        _load();
                      }
                    : null,
                child: const Text('Previous'),
              ),
              Text('Page $_page', style: const TextStyle(fontWeight: FontWeight.w700)),
              OutlinedButton(
                onPressed: () {
                  setState(() => _page++);
                  _load();
                },
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
