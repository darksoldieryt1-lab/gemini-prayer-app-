import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/models/models.dart';
import '../../core/providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import 'guides_data.dart';

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  int _tab = 0; // 0 = Wazu, 1 = Namaz

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final isShia = p.settings.tradition == Tradition.shia;
    final steps = _tab == 0
        ? (isShia ? GuidesData.shiaWazuSteps : GuidesData.sunniWazuSteps)
        : (isShia ? GuidesData.shiaNamazSteps : GuidesData.sunniNamazSteps);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'Wazu & Namaz Guides',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Complete step-by-step guidance for both Sunni and Shia (Jafari) fiqh.',
          style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12.5),
        ),
        const SizedBox(height: 14),

        // Sunni / Shia Switch
        SegmentedButton<Tradition>(
          segments: const [
            ButtonSegment(value: Tradition.sunni, label: Text('Sunni')),
            ButtonSegment(value: Tradition.shia, label: Text('Shia (Jafari)')),
          ],
          selected: {p.settings.tradition},
          onSelectionChanged: (s) {
            final newTradition = s.first;
            final newMethod =
                newTradition == Tradition.shia ? 0 : 1; // Qum (0) or Karachi (1)
            p.updateSettings(
              p.settings.copyWith(
                tradition: newTradition,
                calculationMethod: newMethod,
              ),
              refetch: true,
            );
          },
        ),
        const SizedBox(height: 10),

        // Wazu / Namaz Switch
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Wazu (Ablution)')),
            ButtonSegment(value: 1, label: Text('Namaz (Prayer)')),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),

        const SizedBox(height: 14),

        ...steps.map((step) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text(
                  step.title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(step.description, style: const TextStyle(height: 1.45)),
                  ),
                  if (step.arabic.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.emerald.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            step.arabic,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiri(
                              fontSize: 20,
                              height: 1.7,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (step.transliteration.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              step.transliteration,
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                          if (step.translation.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              step.translation,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            )),

        if (_tab == 1) ...[
          const SizedBox(height: 12),
          const Text(
            'Daily Rakat Reference',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Prayer')),
                  DataColumn(label: Text('Sunni')),
                  DataColumn(label: Text('Shia (Jafari)')),
                ],
                rows: GuidesData.rakatTable
                    .map((r) => DataRow(cells: [
                          DataCell(Text(r['prayer']!,
                              style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(Text(r['sunni']!)),
                          DataCell(Text(r['shia']!)),
                        ]))
                    .toList(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
