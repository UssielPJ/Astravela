import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design_system/app_theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const paths = ['/inicio', '/cielo', '/mapas', '/nasa', '/eventos'];

  int get selectedIndex {
    if (location.startsWith('/cielo')) return 1;
    if (location.startsWith('/mapas')) return 2;
    if (location.startsWith('/nasa')) return 3;
    if (location.startsWith('/eventos')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: _InstrumentNavigation(
      selectedIndex: selectedIndex,
      onSelected: (index) => context.go(paths[index]),
    ),
  );
}

class _InstrumentNavigation extends StatelessWidget {
  const _InstrumentNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const destinations = <({IconData icon, String label})>[
    (icon: Icons.visibility_outlined, label: 'Inicio'),
    (icon: Icons.explore_outlined, label: 'Mapa'),
    (icon: Icons.contrast_outlined, label: 'Luz'),
    (icon: Icons.satellite_alt_outlined, label: 'NASA'),
    (icon: Icons.calendar_today_outlined, label: 'Agenda'),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: tokens.surface,
          border: Border(top: BorderSide(color: tokens.divider)),
        ),
        child: Row(
          children: List.generate(destinations.length, (index) {
            final destination = destinations[index];
            final selected = selectedIndex == index;
            return Expanded(
              child: Semantics(
                selected: selected,
                button: true,
                label: destination.label,
                child: InkWell(
                  key: Key('primary-nav-${destination.label.toLowerCase()}'),
                  onTap: () => onSelected(index),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 58),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: selected ? tokens.brass : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          destination.icon,
                          size: 20,
                          color: selected ? tokens.brass : tokens.muted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          destination.label,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: selected ? tokens.brass : tokens.muted,
                                fontSize: 11,
                                height: 1.2,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
