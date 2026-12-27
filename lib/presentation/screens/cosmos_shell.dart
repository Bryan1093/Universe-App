import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/jwst_hex_badge.dart';
import '../widgets/nasa_credits_sheet.dart';
import '../widgets/starfield_background.dart';
import 'explore_screen.dart';
import 'lab_screen.dart';
import 'live_radar_screen.dart';
import 'today_screen.dart';

class CosmosShell extends StatefulWidget {
  const CosmosShell({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<CosmosShell> createState() => _CosmosShellState();
}

class _CosmosShellState extends State<CosmosShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final progress = ctrl.progress;

        return StarfieldBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 10, 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.hexagon_outlined,
                          color: CosmosColors.jwstGold,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ASTRALIS',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2.2,
                                  color: CosmosColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Observatorio del Cosmos',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: CosmosColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        JwstHexBadge(
                          label: '${progress.streakDays}d racha',
                          icon: Icons.local_fire_department_rounded,
                          color: CosmosColors.supernovaAmber,
                        ),
                        IconButton(
                          tooltip: 'Créditos NASA y API Key',
                          onPressed: () =>
                              NasaCreditsSheet.show(context, ctrl),
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            color: CosmosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: [
                        TodayScreen(controller: ctrl),
                        LiveRadarScreen(controller: ctrl),
                        ExploreScreen(controller: ctrl),
                        LabScreen(controller: ctrl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (idx) =>
                  setState(() => _selectedIndex = idx),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome_rounded),
                  label: 'Hoy',
                ),
                NavigationDestination(
                  icon: Icon(Icons.radar_outlined),
                  selectedIcon: Icon(Icons.radar_rounded),
                  label: 'Radar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Explorar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.science_outlined),
                  selectedIcon: Icon(Icons.science_rounded),
                  label: 'Lab',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
