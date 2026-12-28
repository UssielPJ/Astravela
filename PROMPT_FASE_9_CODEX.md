# Fase 9 — Rediseño integral de Astravela

Actúa como ingeniero senior de Flutter, diseñador de producto móvil especializado en interfaces científicas y responsable de QA. Ejecuta la fase 9 del proyecto Astravela de principio a fin. El propietario ha aprobado un nuevo diseño visual desarrollado en Stitch/Gemini. **La prioridad de esta fase es transformar toda la capa de presentación según esa identidad, sin retroceder en las funcionalidades ni en la fiabilidad científica logradas en las fases 1–8.**

## 1. Contexto y fuente de verdad

Repositorio: `https://github.com/UssielPJ/Astravela.git`. La entrega funcional de fase 8 fue publicada como `2bed207d44d44100f02206cc33ae1be6939d73bf`. El estado reportado del 28 de diciembre de 2026 registra 86 tests Flutter, 5 tests Node y 4 casos de Firestore Emulator aprobados, build APK debug y evidencia AVD. No asumir que esos tests siguen aprobados sin ejecutarlos; verificar el estado actual del repositorio.

Antes de modificar código:

1. Lee `AGENTS.md` (incluidas reglas subordinadas), README, el archivo de estado del proyecto (p. ej. `PROJECT_STATUS.md`), ADR aplicables, documentación de arquitectura, `docs/TESTING.md`, reglas de privacidad/procedencia, roadmap y los documentos de proyecto existentes.
2. Lee íntegramente la identidad visual V2.2 que el propietario colocará en la raíz, bajo el nombre que ya usa el repo (p. ej. `IDENTIDAD_VISUAL.md` o `IDENTIDAD_VISUAL_V2.md`). Es la referencia visual que sustituye las versiones anteriores. Localiza los cinco HTML y capturas suministrados en el proyecto o adjuntos, si están disponibles. No es obligatorio que sus nombres sean los originales; identificar por el título de cada HTML. No asumir que HTML o screenshots están dentro del repo si no los ves. Si faltan las referencias, usar la descripción del documento; si falta el documento V2.2, pedirlo y no empezar una implementación visual basada en V1.
3. Revisa `git status`, rama, HEAD, `origin/main`, cambios del propietario, baseline de pantallas y suite de pruebas. No descartar, sobrescribir ni subir cambios ajenos. Si hay divergencia o conflicto, conservar trabajo y informar antes de cualquier operación destructiva. No usar force push.
4. Inventaría rutas, controladores, widgets, repositorios, estados de datos, tema, activos y pruebas. Identifica qué pantalla actual corresponde a cada nueva vista y qué funciones secundarias deben conservarse. Registra un plan breve de migración y evidencias de baseline en los documentos existentes; no te detengas en el plan si no hay bloqueador.
5. Si hay referencias al sistema anterior en documentación activa, reemplázalas con V2.2 o márcalas obsoletas. No borrar historial, ADR ni documentación científica.

## 2. Alcance visual obligatorio

Construye un sistema de diseño reusable, no cinco pantallas aisladas. Migrar a tema y componentes Flutter nativos, preservando Riverpod, go_router, repositorios/contratos de dominio, motor astronómico, sensores, ubicación, notificaciones, caché y MapLibre. No usar WebView, Tailwind ni SVG estático como sustituto de mapas o instrumentos funcionales.

La identidad definitiva: **observatorio de campo contemporáneo**, base obsidiana #07080C, bandas #0B0D13 y #0E1118, latón #D4B475, texto #F2EFE9 y #9A968E, estados #7AA2C7 y #C98A5B. Divisores de 1dp en latón al 14 %, selección de 2dp, superficies rectangulares sin sombras/elevación/glassmorphism; tipografías Instrument Serif, Inter y JetBrains Mono (valores tabulares). Utilizar exactamente los tokens y las escalas del archivo V2.2. Fuentes empaquetadas localmente con licencias verificadas y fallback legible; no depender de fuentes remotas. Respetar escalado del texto, accesibilidad, insets y navegación real Android. No reproducir la barra iPhone simulada, el nombre Astraea, el texto 16 PRO ni cifras falsas de batería. Mantener el nombre Astravela y package actual.

Centralizar color, tipografía, espaciado, bordes, tiempos de transición, modo rojo y significado de estados mediante ThemeData/TextTheme, ThemeExtension o equivalente coherente. Reutilizar banda instrumental, cabecera de estación, matriz métrica, fila cronológica, tabla cartográfica, selector lineal, indicador de estado/disponibilidad, inspector de objeto, barra inferior plana, interruptor lineal/cuadrado para recordatorios y estados vacío/loading/error/offline. Evitar código muerto/duplicado y mezclar componentes de V1 con V2. No introducir fondos animados globales, tarjetas flotantes, neón ni efectos innecesarios.

## 3. Navegación y pantallas principales

Adopta la estructura de la maqueta, con ajuste semántico temporal para la fase 8:

**Inicio · Mapa · Luz · NASA · Agenda**

La etiqueta Luz representa la pantalla Bortle del diseño sin afirmar que exista una clasificación Bortle validada. Conserva el patrón visual original y prepara la identidad de la escala Bortle futura, no la actives artificialmente. Mantén compatibilidad con rutas/deep links, botón Atrás, estado de pestaña, navegación de notificaciones y demás flujos previos. Los destinos secundarios siguen visibles: ajustes/perfil y alertas desde Inicio; pronóstico desde condiciones; brújula/módulo de búsqueda y selección desde Mapa; alertas y recordatorios desde Agenda. No eliminar funciones previas para conseguir cinco pestañas.

### 3.1 Inicio — Observatorio

Implementa la estructura HTML V2: estación activa con acceso a cambio de localidad, contexto horario real (LST solo si está validado), banda editorial de condiciones, matriz de tres métricas y lista de observación sincronizada con el estado existente. El titular debe basarse en información disponible; no usar «Clase 3 · Cielo rural» ni SQM inventado. Sustituye esos campos del ejemplo por pronóstico real, datos astronómicos calculados y, cuando esté disponible con su procedencia, radiancia histórica de celda. Seeing y transparencia solo con fuentes validadas; de lo contrario mostrar nubosidad/humedad con etiquetas correctas. Mantén ventana de observación como estimación y no extender más allá de su validez. Conserva acceso al pronóstico, selección horaria, detalles, GPS explícito, favoritos, brújula y alertas. No convertir AstroScore DEMO en un dato real: si se conserva, etiquétalo como experimental.

### 3.2 Mapa — Bóveda celeste

Adapta el planetario existente de 518 estrellas a la gramática visual HTML: cabecera AZ/ALT, retícula tenue, selección en latón, controles de ±15° y centrado, franjas de selección de constelaciones u objetos disponibles e inspector integrado no modal. Los controles deben usar el controlador real de orientación y proyección; no rotar un dibujo falso ni mantener altitud estática. Preserva selección, búsqueda, capas, zoom/pan, tiempo/simulación, lista accesible, deep links, tránsito al modo físico y retorno manual, brújula, bloqueo solar y calidad de orientación. Mantén el modo de planificación virtual de fase 8: localidad virtual, timezone confirmado, sin sensores físicos. No agregar constelaciones, límites IAU, estrellas, magnitudes, datos de catálogo ni posiciones ficticias copiando del SVG.

### 3.3 Luz — cartografía de radiancia nocturna

Reutiliza MapLibre 0.5.0 y todos los flujos funcionales de fase 8. Lleva al tema V2 la composición del HTML Bortle: encabezado, mapa principal, leyenda, controles de capas/opacity y tabla de lugares. **El dato real es EOG Annual VIIRS Nighttime Lights V2.2 average_masked, 2024, 300 celdas agregadas de 1° para México y margen, nW/cm²/sr. No convertir radiancia en Bortle, SQM o cielo oscuro observado.** Mostrar las cinco categorías relativas del motor existente, fuente/fecha/licencia/atribución, resolución efectiva, incertidumbre y cobertura explícita; conservar Natural Earth offline y no añadir servicios o tile servers. Mostrar lectura de celda en lugar de SQM y tabla de sitios con datos disponibles, sin inventar radios, sitios, direcciones, distancias o accesibilidad. Mantén pan/pinch, escala, norte, selección independiente de observador, recenter, lugares guardados, edición/borrado, comparación de hasta tres, promoción solo con IANA, búsqueda explícita, condiciones y Cielo virtual. Conservar caché meteorológico por lugar, funcionamiento offline, privacidad y atribuciones. Zonas potenciales significan menor radiancia relativa, no lugares recomendados o seguros.

### 3.4 NASA — nueva pantalla editorial

Reproduce la jerarquía del HTML NASA (imagen/caption editorial, bloque ISS 2×2, listado NEO) con el sistema común, estados robustos y navegación. La fase 8 no dispone de adaptadores APOD/ISS/NEO; esta fase no autoriza integraciones externas o científicas nuevas. Si no existe un medio autorizado, presenta banda editorial sobria con estado «Integración pendiente»; no uses la URL temporal de Stitch, imágenes IA como APOD, fechas ficticias, supuestas coordenadas orbitales, velocidad, distancias, riesgo, magnitudes ni nombres de NEO del HTML. Si es útil para QA, usa fixtures explícitamente DEMO/test, aislados de producción. Los elementos que dependen de API muestran «No disponible» y la explicación correspondiente. No iniciar Firebase, pedir secretos/API keys, contratar servicios, crear cuentas o simular actualizaciones. Preparar componentes desacoplados para futuras fuentes sin fingir que están conectadas.

### 3.5 Agenda — calendario celeste

Reproduce meses con subrayado, cronología, tres columnas de fecha/hora, evento/contexto y control lineal de recordatorio. Generar períodos y conteos reales con el calendario existente, usar hora local e IANA correctamente. Preserva detalle, favoritos, recordatorios existentes, avance, edición/cancelación, deduplicación, historial, preferencias, permiso explícito, deep links y modo offline. El switch muestra el estado real reconciliado, no simula una notificación programada. Solo fases lunares y estaciones validadas generan recordatorios reales según capacidades de fase 7. Los fenómenos de referencia no son alertables por defecto. No solicitar permiso en startup ni incorporar alarmas exactas.

## 4. Migración del resto de pantallas

Extiende el sistema V2 a TODA la app: brújula, forecast, detalle de evento y objeto, búsqueda de localidad/GPS, ajustes/perfil, centro de alertas, favoritos, permisos, onboarding si existe, comparación/edición de sitios, selección de mapa, estados offline/cached/stale, loading/error/empty, diálogos, hojas de detalle y navegación secundaria. Seguir la gramática aprobada cuando no haya maqueta individual. Mantener contenido, controles, acciones y procedencia existentes, pero eliminar el lenguaje gráfico V1. Modo rojo nocturno independiente y coherente; movimiento reducido efectivo. No ocultar datos técnicos esenciales ni añadir texto decorativo.

## 5. Reglas de ciencia, seguridad y privacidad

- No alterar algoritmos astronómicos, catálogos, fórmulas, categorías VIIRS, contratos ni límites de precisión para lograr una captura visual. Mantén procedencia, unidades, zona temporal, posición local/virtual, calidad de sensores y etiquetas DEMO.
- No crear nuevos datos/servicios científicos ficticios, no presentar cache/stale como live, no convertir radiancia a Bortle/SQM y no estimar seeing con humedad. No agregar APIs de pago, OSM público, Black Marble, World Atlas, mapas de calle/terreno/rutas, alertas solares/NEO o integraciones ajenas al alcance.
- No añadir permisos, credenciales, cuentas, telemetría, seguimiento en background, despliegues Firebase, polling innecesario ni solicitudes por rebuild.
- Preservar ubicación explícita, coordenadas sensibles locales, caché per-place, fallback offline, prevención de exposición; no incluir coordenadas GPS reales ni secretos en screenshots/logs/fixtures/commit.
- Mantener bloqueo de guía solar, estados de horizonte/refracción y restricciones científicas de brújula/planetario.
- No elevar el nombre provisional, licencia de código, paquete ni términos de proveedores a aprobados comercialmente.

## 6. Pruebas y validación reproducible

Ejecuta gates al principio y al final. Usa las rutas/comandos reales del repo y registra resultados exactos, no presumas éxito. Corrige las regresiones de fase 9 y conserva las pruebas científicas, de sensores, notificaciones, geodatos y backend. No cambiar expectativas de tests de dominio para encubrir regresiones.

- `dart format --output=none --set-exit-if-changed lib test` (incluye tool u otros directorios si corresponden), `flutter analyze`, `flutter test`: conservar las 86 pruebas baseline reportadas o explicar cualquier diferencia justificada y añadir tests de widgets/tema/navegación.
- Backend lint/build/Node tests y Firestore Emulator de reglas conforme a documentación; sin deploy.
- Tests nuevos: tokens/temas y red mode; cambio tab/restauración/deep links; flujo principal y accesos a rutas previas; interacción mapa y selector virtual; UI de radiancia (nW/cm²/sr, año, sin clase Bortle/SQM, fuera de cobertura); NASA sin datos y sin llamadas de red; switch de recordatorios real; snapshots de estados loading/error/offline; texto ampliado y controles accesibles. Evitar tests frágiles basados únicamente en texto de fixture.
- `flutter build apk --debug`; verificar app ID, min/target API, permisos, tamaño y SHA-256. Instalar el APK final en AVD Android si existe, comprobar arranque y logcat.
- Inspeccionar manualmente las cinco pestañas y pantallas secundarias; obtener capturas individuales en `apps/mobile/artifacts/screenshots/` con prefijo `phase9-`, sin coordenadas sensibles. Comparar con los HTML/capturas del propietario, revisar fidelidad, espacio, jerarquía, navegación y ausencia de overflow. Validar viewport aproximado de 390×884 dp, dispositivo compacto, landscape, tablet y texto 1.3×/2×, TalkBack cuando esté disponible. Verificar hit areas 48dp y contraste. No recortar información crítica.
- Probar uso real de mapas con capa, tabla, comparación, animación/pan/zoom, transición Mapa↔Luz, cambio de localidad, seguimiento/manual, agenda y recordatorios, offline force-stop/relaunch, modo rojo y reduced motion.
- Rendimiento: fase 8 registró ~456 MB PSS debug, APK ~260 MB y una muestra de 7 frames insuficiente para afirmar FPS. Registra mediciones comparables e investiga regresiones visuales y de memoria si existen. Si hay teléfono físico, medir profile/release; en otro caso no afirmar resultados de hardware real ni garantías de FPS. Evitar fuentes/medios pesados, re-render global por sensores, recreación excesiva de MapLibre y polling.
- Escanea secretos, código DEMO presentado como real, artefactos prohibidos y permisos. `git diff --check`. No trackear APK, caches, configuraciones secretas ni archivos de build. Si hay gate que no puede ejecutarse, identifica exactamente cuál, por qué y cómo validarlo: no marcar la fase como plenamente aprobada sin evidencia.

## 7. Entrega y publicación

Actualiza el archivo de estado, los documentos de diseño/arquitectura pertinentes y notas de pruebas con: cambios concretos, navegación/mapeo de rutas conservadas, tokens y licencias, lista de funcionalidades de fase 8 preservadas, discrepancias visuales justificadas, capturas, baseline/final de tests, build y tamaño/hash, rendimiento, límites de datos y pendientes (NASA/ISS/NEO reales, Bortle/SQM validado, QA física, licencias y políticas de proveedores).

Al terminar, si las pruebas y gates requeridos pasan, revisa el diff y realiza un commit descriptivo solo de los cambios de fase 9 y referencias permitidas; publica los cambios en el remoto GitHub autorizado usando el flujo/rama del repo y verifica HEAD/remoto (no force push, no mezclar ediciones ajenas). Si un gate falla, intenta resolverlo; si sigue bloqueado, conserva el trabajo, informa estado exacto y no publiques como fase aprobada. No publiques APK, no hagas release de producción ni despliegues Firebase.

Devuelve un resumen final en español, commit y remoto si se publicaron, evidencia exacta de tests, ruta del APK local, capturas, cambios visuales y limitaciones. No comiences fase 10.
