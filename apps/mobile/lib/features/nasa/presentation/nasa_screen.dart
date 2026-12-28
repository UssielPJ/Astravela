import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';

class NasaScreen extends StatelessWidget {
  const NasaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          key: const Key('nasa-scroll'),
          slivers: [
            const SliverToBoxAdapter(
              child: InstrumentHeader(
                label: 'Observación en contexto',
                title: 'NASA y misiones',
              ),
            ),
            const SliverToBoxAdapter(
              child: EditorialBand(
                eyebrow: 'Contenido editorial',
                title: 'Integración pendiente',
                subtitle: 'Astravela aún no dispone de un adaptador autorizado para APOD. No se muestran imágenes, fechas ni créditos simulados.',
              ),
            ),
            const SliverToBoxAdapter(
              child: InstrumentSectionHeader(
                title: 'Estación espacial internacional',
              ),
            ),
            SliverToBoxAdapter(
              child: DecoratedBox(
                decoration: BoxDecoration(color: tokens.bandB),
                child: const _UnavailableMatrix(),
              ),
            ),
            const SliverToBoxAdapter(
              child: InstrumentSectionHeader(
                title: 'Objetos cercanos a la Tierra',
              ),
            ),
            const SliverToBoxAdapter(
              child: AvailabilityBand(
                key: Key('nasa-no-data'),
                title: 'No disponible',
                message: 'No hay conexión configurada a una fuente NEO. Esta vista no realiza llamadas de red, no solicita claves y no atribuye riesgos sin datos respaldados.',
                icon: Icons.satellite_alt_outlined,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'APOD, telemetría ISS y aproximaciones NEO requieren proveedores, procedencia, caché, licencias y validación científica aprobados en una fase futura. NASA no está afiliada con Astravela.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableMatrix extends StatelessWidget {
  const _UnavailableMatrix();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(1);
      final columns = textScale > 1.3
          ? 1
          : constraints.maxWidth >= 520
          ? 4
          : 2;
      const metrics = [
        ('LATITUD', 'No disponible'),
        ('LONGITUD', 'No disponible'),
        ('ALTITUD', 'No disponible'),
        ('VELOCIDAD', 'No disponible'),
      ];
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: textScale > 1.3 ? 180 : 108,
        ),
        itemCount: metrics.length,
        itemBuilder: (context, index) => InstrumentMetric(
          label: metrics[index].$1,
          value: '—',
          note: metrics[index].$2,
        ),
      );
    },
  );
}
