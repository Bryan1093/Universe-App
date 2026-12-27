import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../../domain/models/cosmic_object.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmic_image_banner.dart';
import '../widgets/cosmos_glass_card.dart';
import '../widgets/image_zoom_viewer.dart';
import '../widgets/jwst_hex_badge.dart';
import 'cosmic_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _parseAccent(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return CosmosColors.pulsarCyan;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final query = _searchCtrl.text.trim().toLowerCase();
    final favorites = ctrl.progress.favoriteIds;
    final completedQuizzes = ctrl.progress.completedQuizIds;

    final filtered = ctrl.objects.where((obj) {
      if (_selectedFilter == 'favorites' && !favorites.contains(obj.id)) {
        return false;
      } else if (_selectedFilter != 'all' &&
          _selectedFilter != 'favorites' &&
          obj.category.name != _selectedFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return obj.name.toLowerCase().contains(query) ||
          obj.tagline.toLowerCase().contains(query) ||
          obj.summary.toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Buscar agujeros negros, planetas, rovers...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: CosmosColors.observatorySurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: CosmosColors.border),
            ),
          ),
        ),
        if (query.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: ctrl.isSearchingNasa
                  ? null
                  : () => ctrl.searchNasaArchive(query),
              icon: const Icon(Icons.public_rounded, size: 16),
              label: Text(
                ctrl.isSearchingNasa
                    ? 'Buscando en NASA...'
                    : 'Buscar fotos reales de "$query" en NASA',
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'Todos',
                selected: _selectedFilter == 'all',
                onTap: () => setState(() => _selectedFilter = 'all'),
              ),
              _FilterChip(
                label: 'Favoritos',
                selected: _selectedFilter == 'favorites',
                onTap: () => setState(() => _selectedFilter = 'favorites'),
              ),
              ...CosmicCategory.values.map(
                (cat) => _FilterChip(
                  label: cat.label,
                  selected: _selectedFilter == cat.name,
                  onTap: () => setState(() => _selectedFilter = cat.name),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (ctrl.searchError != null) ...[
          CosmosGlassCard(
            borderColor: CosmosColors.redGiantRose.withValues(alpha: 0.55),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ctrl.searchError!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: CosmosColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: query.isEmpty
                      ? null
                      : () => ctrl.searchNasaArchive(query),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ] else if (ctrl.searchResults.isNotEmpty) ...[
          const Text(
            'RESULTADOS EN ARCHIVO NASA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: CosmosColors.jwstGold,
            ),
          ),
          if (ctrl.lastTranslatedQuery != null &&
              ctrl.lastTranslatedQuery!.toLowerCase() != query.toLowerCase()) ...[
            const SizedBox(height: 2),
            Text(
              'Buscado en NASA como: "${ctrl.lastTranslatedQuery}"',
              style: const TextStyle(
                fontSize: 11,
                color: CosmosColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ctrl.searchResults.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final item = ctrl.searchResults[idx];
                return GestureDetector(
                  onTap: () => ImageZoomViewer.open(
                    context,
                    title: item.title,
                    imageUrl: item.imageUrl,
                    credit: 'Fuente: ${item.center} / NASA',
                    description: item.description,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 180,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: item.imageUrl,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              color: Colors.black.withValues(alpha: 0.65),
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
        ],

        if (filtered.isEmpty)
          const CosmosGlassCard(
            child: Text(
              'No encontramos objetos en el catálogo local con ese filtro.',
              style: TextStyle(color: CosmosColors.textSecondary),
            ),
          )
        else
          ...filtered.map((obj) {
            final accent = _parseAccent(obj.accentHex);
            final quizDone = completedQuizzes.contains(obj.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CosmosGlassCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CosmicDetailScreen(
                      controller: ctrl,
                      object: obj,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CosmicImageBanner(
                      imageUrl: ctrl.imageUrlForObject(obj.id),
                      height: 132,
                      badgeText: obj.imageBadge,
                      accentColor: accent,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        JwstHexBadge(label: obj.category.label, color: accent),
                        if (quizDone)
                          const JwstHexBadge(
                            label: 'Quiz ✓',
                            color: CosmosColors.habitableEmerald,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      obj.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      obj.tagline,
                      style: const TextStyle(
                        fontSize: 13,
                        color: CosmosColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Distancia: ${PhysicsCalculator.formatDistance(obj.distanceLightYears)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: CosmosColors.jwstGold,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
