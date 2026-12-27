import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../theme/cosmos_colors.dart';
import 'cosmos_glass_card.dart';

class NasaCreditsSheet extends StatefulWidget {
  const NasaCreditsSheet({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  static void show(BuildContext context, CosmosController controller) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CosmosColors.observatorySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => NasaCreditsSheet(controller: controller),
    );
  }

  @override
  State<NasaCreditsSheet> createState() => _NasaCreditsSheetState();
}

class _NasaCreditsSheetState extends State<NasaCreditsSheet> {
  late final TextEditingController _keyCtrl;

  @override
  void initState() {
    super.initState();
    _keyCtrl = TextEditingController(
      text: widget.controller.isUsingDemoKey
          ? ''
          : widget.controller.activeApiKey,
    );
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Créditos & API Key NASA',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: CosmosColors.jwstGold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            CosmosGlassCard(
              borderColor: CosmosColors.pulsarCyan.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.controller.isUsingDemoKey
                        ? 'Modo actual: DEMO_KEY (límite compartido)'
                        : 'Modo actual: API Key personal activa ✓',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: widget.controller.isUsingDemoKey
                          ? CosmosColors.supernovaAmber
                          : CosmosColors.habitableEmerald,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'APOD, DONKI (Sol), EPIC (Tierra), EONET, Exoplanetas y la Biblioteca de Imágenes ya funcionan sin clave. Solo Asteroides (NeoWs) usa API Key gratis de api.nasa.gov (1,000 consultas/hora):',
                    style: TextStyle(
                      fontSize: 12,
                      color: CosmosColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keyCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Pegá tu NASA API Key...',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: CosmosColors.jwstGold,
                        foregroundColor: CosmosColors.deepVoid,
                      ),
                      onPressed: () async {
                        await widget.controller
                            .setCustomNasaApiKey(_keyCtrl.text);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text(
                        'Guardar API Key',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const CosmosGlassCard(
              child: Text(
                'ASTRALIS es una aplicación educativa independiente. No está afiliada ni respaldada por la NASA, ESA o JPL.\n\n'
                '• Imágenes y datos en vivo: NASA APOD, Image & Video Library, NeoWs, DONKI, EPIC, EONET y Exoplanet Archive (Caltech/NASA).\n'
                '• Mapa estelar: Coordenadas astronómicas públicas J2000.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: CosmosColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
