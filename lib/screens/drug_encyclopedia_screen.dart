import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/drug_info.dart';
import '../data/drug_repository.dart';

/// دليل الأدوية: بيانات حقيقية من openFDA (إدارة الغذاء والدواء الأمريكية)
/// تُقرأ من Cloud Firestore عند وجود إعدادات Firebase، أو من اللقطة المحلية.
class DrugEncyclopediaScreen extends StatefulWidget {
  const DrugEncyclopediaScreen({super.key});

  @override
  State<DrugEncyclopediaScreen> createState() => _DrugEncyclopediaScreenState();
}

class _DrugEncyclopediaScreenState extends State<DrugEncyclopediaScreen> {
  final _search = TextEditingController();

  List<DrugInfo> _drugs = const [];
  List<DrugInfo> _online = const [];
  bool _loading = true;
  bool _onlineLoading = false;
  String? _onlineError;
  String _source = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final drugs = await DrugRepository.getDrugs();
    if (!mounted) return;
    setState(() {
      _drugs = drugs;
      _loading = false;
      _source = DrugRepository.firestoreConfigured
          ? 'من قاعدة Cloud Firestore'
          : 'من اللقطة المحلية المرفقة';
    });
  }

  Future<void> _searchOnline() async {
    final q = _search.text.trim();
    if (q.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسم الدواء الأول للبحث في قاعدة FDA')),
      );
      return;
    }
    setState(() {
      _onlineLoading = true;
      _onlineError = null;
    });
    try {
      final results = await DrugRepository.searchOnline(q);
      if (!mounted) return;
      setState(() {
        final known = <String>{..._drugs.map((d) => d.id), ..._online.map((d) => d.id)};
        _online = [
          ...results.where((d) => !known.contains(d.id)),
          ..._online.where((d) => !results.any((r) => r.id == d.id)),
        ];
        _onlineLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _onlineLoading = false;
        _onlineError = 'تعذر الاتصال بقاعدة FDA — تحقق من الإنترنت وحاول مجددًا';
      });
    }
  }

  List<DrugInfo> get _filtered {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return _drugs;
    return _drugs
        .where((d) =>
            d.brand.toLowerCase().contains(q) ||
            d.generic.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text('دليل الأدوية'),
            Text(
              'بيانات موثقة من openFDA (FDA)',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _searchOnline(),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الدواء…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _onlineLoading ? null : _searchOnline,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: _onlineLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text('🌐 في FDA'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_done_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'المصدر: $_source',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!_loading)
                  Text(
                    '${_filtered.length + _online.length} دواء',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (_onlineError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _onlineError!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final local = _filtered;
    final all = [...local, ..._online];
    if (all.isEmpty) {
      return EmptyGuide(
        emoji: _search.text.trim().isEmpty ? '💊' : '🔍',
        title: _search.text.trim().isEmpty
            ? 'لا توجد بيانات أدوية بعد'
            : 'لا توجد نتائج لبحثك',
        subtitle: _search.text.trim().isEmpty
            ? 'أعد مزامنة البيانات من openFDA أو فعّل Firebase'
            : 'جرّب اسمًا تجاريًا آخر أو اضغط «في FDA» للبحث المباشر',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: all.length,
      itemBuilder: (context, i) {
        final drug = all[i];
        return _DrugTile(
          drug: drug,
          isOnline: local.indexWhere((d) => d.id == drug.id) < 0,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DrugDetailScreen(drug: drug)),
          ),
        );
      },
    );
  }
}

class _DrugTile extends StatelessWidget {
  const _DrugTile({
    required this.drug,
    required this.isOnline,
    required this.onTap,
  });

  final DrugInfo drug;
  final bool isOnline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: drug.isRx ? AppColors.rxLight : AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(drug.isRx ? '💊' : '🌿', style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _capitalize(drug.brand),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isOnline)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.accentLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                '🌐',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _capitalize(drug.generic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (drug.dosageForm != null) ...[
                            Flexible(
                              child: Text(
                                drug.dosageForm!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: drug.isRx
                                  ? AppColors.rxLight
                                  : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              drug.rxLabel,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: drug.isRx
                                    ? AppColors.rx
                                    : AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DrugDetailScreen extends StatelessWidget {
  const DrugDetailScreen({super.key, required this.drug});

  final DrugInfo drug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بيانات الدواء')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(drug.isRx ? '💊' : '🌿',
                        style: const TextStyle(fontSize: 34)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _capitalize(drug.brand),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _capitalize(drug.generic),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _RxBadge(drug: drug),
                    const Spacer(),
                    Text(
                      drug.productType?.replaceAll('HUMAN ', '') ?? '',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _InfoCard(
            emoji: '🏭',
            title: 'الشركة المصنعة',
            value: drug.manufacturer ?? 'غير متوفر',
          ),
          _InfoCard(
            emoji: '📦',
            title: 'الشكل الصيدلي',
            value: drug.dosageForm ?? 'غير متوفر',
          ),
          _InfoCard(
            emoji: '➡️',
            title: 'طريقة الاستعمال',
            value: drug.route.isEmpty ? 'غير متوفر' : drug.route.join('، '),
          ),
          _InfoCard(
            emoji: '🧪',
            title: 'المكونات الفعالة',
            value: drug.ingredients.isEmpty
                ? 'غير متوفر'
                : drug.ingredients.join('\n'),
          ),
          if (drug.marketing != null)
            _InfoCard(
              emoji: '🏷️',
              title: 'التصنيف التسويقي',
              value: drug.marketing!,
            ),
          if (drug.firstPackage != null)
            _InfoCard(
              emoji: '🗂️',
              title: 'عبوات متوفرة (${drug.packages})',
              value: drug.firstPackage!,
            ),
          const SizedBox(height: 10),
          const _Disclaimer(),
        ],
      ),
    );
  }
}

class _RxBadge extends StatelessWidget {
  const _RxBadge({required this.drug});

  final DrugInfo drug;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: drug.isRx ? Colors.white.withValues(alpha: 0.22) : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        drug.rxLabel,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: drug.isRx ? Colors.white : AppColors.primaryDark,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.emoji,
    required this.title,
    required this.value,
  });

  final String emoji;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppColors.accent),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'هذه البيانات من قاعدة openFDA التابعة لإدارة الغذاء والدواء الأمريكية، '
              'وهي للأغراض المعلوماتية فقط — لا تعتمد عليها لاتخاذ قرارات طبية، '
              'واستشر الصيدلي قبل أي استخدام.',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyGuide extends StatelessWidget {
  const EmptyGuide({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String emoji;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _capitalize(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1).toLowerCase();
}
