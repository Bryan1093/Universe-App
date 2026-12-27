import 'package:flutter/material.dart';

import 'application/cosmos_controller.dart';
import 'data/repositories/cosmos_catalog_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'data/services/nasa_api_service.dart';
import 'presentation/screens/cosmos_shell.dart';
import 'presentation/theme/cosmos_colors.dart';
import 'presentation/theme/cosmos_theme.dart';

class AstralisApp extends StatefulWidget {
  const AstralisApp({
    super.key,
    this.catalogRepository,
    this.progressRepository,
    this.nasaApiService,
  });

  final CosmosCatalogRepository? catalogRepository;
  final ProgressRepository? progressRepository;
  final NasaApiService? nasaApiService;

  @override
  State<AstralisApp> createState() => _AstralisAppState();
}

class _AstralisAppState extends State<AstralisApp> {
  late final CosmosController _controller;
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _controller = CosmosController(
      catalogRepository:
          widget.catalogRepository ?? const AssetCosmosCatalogRepository(),
      progressRepository:
          widget.progressRepository ?? FileProgressRepository(),
      nasaApiService: widget.nasaApiService ?? HttpNasaApiService(),
    );
    _initFuture = _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASTRALIS: Observatorio del Cosmos',
      debugShowCheckedModeBanner: false,
      theme: CosmosTheme.dark(),
      home: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Error iniciando observatorio: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: CosmosColors.redGiantRose),
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState != ConnectionState.done ||
              !_controller.isInitialized) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ASTRALIS',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 6,
                        color: CosmosColors.jwstGold,
                      ),
                    ),
                    SizedBox(height: 16),
                    CircularProgressIndicator(color: CosmosColors.jwstGold),
                  ],
                ),
              ),
            );
          }

          return CosmosShell(controller: _controller);
        },
      ),
    );
  }
}
