# Prompt maestro para Codex — aplicación móvil de astronomía

> Antes de ejecutar este prompt, reemplaza `NOMBRE_APP` por el nombre elegido. Conserva `IDENTIDAD_VISUAL.md` en la raíz de la carpeta de trabajo. Opcionalmente coloca la maqueta visual de inicio en `references/home-concept.png`.

Actúa como ingeniero de software principal, arquitecto mobile/backend/cloud, diseñador UI/UX especializado en aplicaciones inmersivas, desarrollador Android y responsable de calidad. Trabaja directamente sobre mi carpeta de proyecto. Tu objetivo no es solo explicarme cómo desarrollar la aplicación: debes construir y verificar su FASE 0 (fundación del proyecto) y FASE 1 (primera vertical funcional de interfaz). Deja una arquitectura que permita incorporar el resto de las funcionalidades sin reescribir los cimientos.

## 1. Identidad y objetivo del producto

Nombre comercial: **NOMBRE_APP**. Nombre del repositorio: el slug del nombre elegido en minúsculas; utiliza guiones si es necesario. El identificador Android y el propietario del GitHub no se inventan como definitivos: solicita confirmación si son ambiguos; un identificador de desarrollo provisional documentado es aceptable si aún no está elegido.

Quiero construir un observatorio astronómico de bolsillo para Android primero, extensible a iOS y web. Combina astronomía científica, tiempo meteorológico, personalización por ubicación, herramientas de orientación, alertas y un planetario digital. La interfaz debe sentirse premium, cinematográfica, rica en información y original; NO debe ser minimalista, ni un dashboard genérico con tarjetas sin identidad.

**Lee completo `IDENTIDAD_VISUAL.md` antes de diseñar o editar UI.** Es la fuente de verdad para la estética, los tokens visuales, la jerarquía, la pantalla de inicio, los estados, los temas y el movimiento. Si existe `references/home-concept.png`, úsala como referencia visual de composición, no como una imagen plana de toda la interfaz. El archivo menciona ASTRAL como nombre provisional: sustituye ese nombre en la UI nueva por NOMBRE_APP, pero preserva la referencia original sin ediciones innecesarias. No copies logotipos ni interfaces de terceros. Si el archivo falta, avísame antes de improvisar la identidad y realiza únicamente las tareas independientes de diseño.

## 2. Antes de escribir código

1. Inspecciona el directorio actual (archivos, estado Git, remotos, instrucciones AGENTS.md existentes). Respeta el trabajo previo y no borres archivos que no hayas creado. No dupliques carpetas si ya existe un proyecto.
2. Comprueba las herramientas disponibles: Git, GitHub CLI o integración GitHub, Flutter/Dart, Node.js, gestor de paquetes, JDK, Android SDK/Gradle, Firebase CLI y emuladores disponibles. Usa `flutter doctor -v` cuando Flutter esté instalado. Documenta las versiones concretas detectadas. No instales herramientas globales sin autorización si no están disponibles; entrega comandos específicos para el entorno.
3. Consulta documentación oficial para verificar compatibilidad, mantenimiento, licencias, API levels, permisos Android, políticas de publicación, cuotas y costos. Evita dependencias obsoletas o ficticias. No supongas acceso a Internet o credenciales. Si una fuente no se puede consultar, señala «pendiente de verificar».
4. Presenta un plan breve y luego ejecuta todas las tareas seguras y no bloqueadas. No me pidas confirmar cada detalle menor: toma decisiones razonables y regístralas; solicita aprobación para gastos, credenciales, cambios de cuentas, publicaciones fuera del repo autorizado o operaciones destructivas.

## 3. Tecnologías y decisiones iniciales

Prioriza la simplicidad operativa, control del costo y extensibilidad. Usa versiones estables y compatibles, registra las dependencias bloqueadas y justifica cualquier sustitución importante en un ADR. Instala solo lo necesario para las fases actuales.

- **Cliente móvil:** Flutter + Dart, Android primero. Material 3 como base de accesibilidad y comportamiento, pero design system personalizado; widgets reutilizables y navegación inferior de cinco secciones. No escribir la app como un WebView de una página web.
- **Estado/navegación:** Riverpod y go_router como opciones iniciales; verificar versiones, integración, necesidad real y usar un solo patrón coherente. Modelos tipados e inmutables, serialización validada. Valorar freezed/json_serializable si aportan beneficio; no generar capas por simple formalidad.
- **Datos:** repositorios y proveedores intercambiables, Dio o HTTP según necesidad, caché persistente SQLite/Drift cuando la fase lo requiera; almacenamiento seguro del dispositivo para material sensible y preferencias locales no sensibles por separado. No introducir una base de datos en la fase inicial si un contrato y fixtures son suficientes.
- **Diseño/movimiento:** Flutter CustomPainter para instrumentos, trazos de constelaciones, retículas y gráficas propias; AnimationController/Tween/Hero para transiciones; evaluar fl_chart, Rive o Lottie para casos concretos, video_player para loops y cached_network_image (o solución equivalente) para imágenes. Usa código de renderizado eficiente y no agregues todos los paquetes solo porque aparecen aquí. Google Fonts o fuentes empaquetadas con licencia verificada; offline sin descarga de fuentes si están incluidas.
- **3D:** evaluar un renderer compatible con Flutter (prueba de rendimiento y licencia de glTF/GLB o renderizado GPU). No introducir un motor 3D pesado sin una prueba de concepto. Usar posters de alta calidad en teléfonos lentos. Identificar representación artística vs posición/escala calculadas.
- **Ubicación y orientación:** geolocator, sensores/rotación y, si hace falta, integración nativa Kotlin mediante platform channels con Android SensorManager. Evaluar API de rotación, calibración, remapeo de ejes, norte verdadero y precisión. La brújula no debe depender exclusivamente del magnetómetro ni confundir norte magnético con verdadero.
- **Cartografía:** valorar MapLibre con un proveedor de tiles y capas autorizado, respetando atribución, cuotas, licencias y condiciones de caché/uso comercial. No usar los servidores públicos de mapas como backend ilimitado.
- **Cloud:** Firebase para Auth opcional, Cloud Firestore, Cloud Messaging (FCM), Cloud Functions v2 con TypeScript/Node.js, App Check, almacenamiento de objetos si es necesario, Remote Config y telemetría solo tras justificar privacidad. Scheduler/Cron para ingestas y alertas. Emulator Suite para pruebas locales. **Firebase Hosting solo para la web/landing/PWA o distribución web de archivos; la app Android se compila e instala como APK/AAB y usa servicios de Firebase como backend.** No desplegar ni habilitar facturación en estas fases.
- **Astronomía:** evaluar Astronomy Engine en JavaScript/TypeScript en el backend y JPL Horizons como referencia de validación; para cálculo local y offline, seleccionar un motor compatible con Dart/nativo y validar con referencias independiente. No inventar posiciones planetarias, efemérides, transformaciones de coordenadas ni precisión. Documentar limitaciones. Prever módulo independiente para modelos avanzados (por ejemplo, propagación SGP4 de satélites), no requerir un microservicio Python en la primera fase sin necesidad técnica.
- **CI:** GitHub Actions con versiones de acciones fijadas a SHA verificable o versiones mantenidas, mínimo `contents: read`, lint/formato, pruebas y APK de depuración bajo demanda o en CI cuando el runner lo permita. Firma y release de producción solo cuando se configuren credenciales de manera segura.

## 4. Arquitectura y estructura del repositorio

Usa un monorepo simple, feature-first, con separación UI/aplicación/dominio/datos solo donde aporte valor. Las entidades de dominio no dependen de Flutter, Firebase, DTO HTTP ni widgets. Las pantallas consultan controladores/providers o view models, no llaman APIs externas directamente. Usa inyección de dependencias, interfaces de repositorio y proveedores fake/real intercambiables. Evita sobrearquitectura, duplicación y archivos gigantes.

Estructura orientativa (ajusta con justificación; no crees docenas de archivos vacíos):

```text
nombre-app/
  AGENTS.md
  IDENTIDAD_VISUAL.md
  README.md
  SECURITY.md
  CONTRIBUTING.md
  .gitignore
  .env.example
  .github/workflows/
  .agent/
    PLANS.md
    plans/
  docs/
    PRODUCT.md
    ARCHITECTURE.md
    ROADMAP.md
    DATA_SOURCES.md
    ASTRONOMY.md
    DESIGN_SYSTEM.md
    DATA_MODEL.md
    SECURITY_PRIVACY.md
    TESTING.md
    BUILD_DEPLOY.md
    PROJECT_STATUS.md
    adr/
  references/                   # solo imágenes autorizadas para uso en repositorio público
  apps/mobile/                  # proyecto Flutter generado y funcional
    lib/
      main.dart
      app/                      # router, bootstrap, app shell
      core/                     # tipos compartidos, errores, tiempo, red, config
      design_system/            # tokens, temas, widgets, tipografía, motion
      features/
        home/
        events/
        event_detail/
        sky_map/
        compass/
        dark_sky_map/
        alerts/
        forecast/
        profile/
        settings/
      l10n/
    assets/
      images/
      videos/
      textures/
      fonts/
    android/
    test/
    integration_test/
  backend/functions/            # mínimo funcional o scaffold explícito con instrucciones
  firebase/                     # configuración, reglas, índices, emuladores
  scripts/                      # acciones repetibles cuando aporten valor
```

Usa `flutter create` para el scaffold real (por ejemplo, crear Android en `apps/mobile`), no simules la estructura generada a mano. Mantén Firebase opcional para arrancar una demo sin credenciales. Si Flutter no está instalado, no presentes una estructura falsa como funcional: crea los docs y módulos independientes posibles, y marca el scaffold/compilación como bloqueados. No mezcles un proyecto web con un APK nativo.

## 5. Documentación para Codex y futuras sesiones

Crea `AGENTS.md` en la raíz antes de implementar. Codex debe leerlo en cada sesión y seguirlo. Redáctalo conciso, accionable y sin duplicar toda la documentación. Contendrá:

- Propósito, estructura de carpetas, fuentes de verdad y enlaces relativos a documentación relevante.
- Instrucciones de instalación, desarrollo, formato, análisis estático, pruebas, build y emuladores, ajustadas a las herramientas reales.
- Convenciones de código: Dart idiomático, tipos explícitos en la frontera, componentes reutilizables, inglés para código, español inicial para interfaz, internacionalización preparada, accesibilidad y errores manejados.
- Regla de diseño: consultar `IDENTIDAD_VISUAL.md` y `docs/DESIGN_SYSTEM.md` en cada cambio visual; evitar cambios arbitrarios a paleta, tipografía, navegación, motion, jerarquía o componentes. Priorizar datos reales sobre efectos decorativos.
- Regla científica: ninguna predicción falsa, confundir datos observados/estimados/simulados, ni mostrar números sin unidad/contexto. Fuentes, fecha, localidad, incertidumbre y staleness. Pruebas de cálculos.
- Regla de seguridad: no secretos ni datos de ubicación precisa en repo o logs; no degradar permisos/reglas para hacer que una prueba pase. No operaciones destructivas ni despliegues no autorizados.
- Definición de terminado: implementación funcional, pruebas reproducibles, docs actualizados, limitaciones explícitas y evidencia de validación.
- Reglas de Git: cambios pequeños y coherentes, no force push, no sobrescribir ramas ni archivos del usuario, revisar el diff y secretos antes de commit.
- Para tareas complejas: leer `.agent/PLANS.md`, crear/actualizar un plan en `.agent/plans/`, describir objetivos comprobables, riesgos, decisiones, validaciones y pendientes. Mantener `docs/PROJECT_STATUS.md` como punto de continuidad; no atribuirse avances no probados.

Crea `.agent/PLANS.md` como formato de planes vivos, y un plan inicial. Crea `docs/PRODUCT.md` con casos de uso y criterios de aceptación; `docs/ROADMAP.md` con entregas priorizadas y dependencias; `docs/ARCHITECTURE.md` con diagramas Mermaid, flujos de información y decisiones; `docs/DATA_SOURCES.md` con endpoints/documentación/cadencia/licencia/costos/fallback; `docs/ASTRONOMY.md` para cálculos y validaciones; `docs/DESIGN_SYSTEM.md` que deriva tokens y componentes de la identidad; `docs/DATA_MODEL.md` con entidades y esquemas; `docs/SECURITY_PRIVACY.md`; `docs/TESTING.md`; `docs/BUILD_DEPLOY.md`; `docs/PROJECT_STATUS.md` con estado, tareas siguientes y bloqueos reales. Usa ADRs para decisiones importantes (Flutter, Firebase, datos y estrategia científica). Crea `README.md` que permita a un nuevo colaborador preparar el proyecto, ejecutar una demo y entender la arquitectura. No dupliques contenido ni crees archivos meramente ornamentales.

Solo agrega AGENTS.md anidados si las restricciones de un módulo son realmente diferentes. Los demás Markdown no son instrucciones automáticas de Codex: AGENTS.md debe indicar explícitamente cuándo leerlos.

## 6. Alcance funcional completo (roadmap, no implementar todo ahora)

1. Inicio: ubicación y hora local, hero de evento visible, estado actual y nocturno, AstroScore, nubosidad, Luna, oscuridad, gráfica horaria interactiva, próxima lista de objetos, accesos rápidos y notificaciones.
2. Calendario: lluvias de meteoros, eclipses solares/lunares, fases lunares, superlunas, conjunciones, oposiciones, elongaciones, ocultaciones, tránsito de cuerpos, equinoccios y solsticios, apariciones de cometas, acercamientos de asteroides, auroras/actividad solar, pasos de ISS y satélites y lanzamientos si hay fuente autorizada. Filtrado por tipo, fecha, visibilidad local, favoritos y relevancia; separar descubrimientos/noticias de eventos observables. No confundir aproximación de un asteroide con que sea visible o peligroso.
3. Detalle: explicación científica y fuentes, horario local, comienzo/fin/máximo cuando sea aplicable, mejor intervalo local estimado, magnitud, brillo/iluminación cuando corresponda, azimut, elevación, radiante, altitud/horizonte, trayectoria, mapas, clima, incertidumbre y recomendaciones específicas. Establecer indicaciones de seguridad para observación solar verificadas con fuentes fiables antes de habilitar funciones relacionadas con el Sol. No garantizar observabilidad.
4. Planetario: mapa celeste interactivo a partir de catálogos válidos, estrellas/constelaciones, objetos de cielo profundo, Sol/Luna/planetas, coordenadas, horizonte, fecha/hora, buscar, zoom, capas, modo manual, simulación temporal diferenciada del tiempo real, modo brújula/sensores. AR opcional tras pruebas. No confundir gráficas ilustrativas con mapa científicamente correcto.
5. Brújula: guía hacia objetivo con azimut verdadero 0–360° desde el norte, elevación relativa al horizonte, orientación del teléfono, diferencia angular por camino más corto, calibración, aviso de calidad, objetivo bajo horizonte/no disponible, guía manual si no hay sensores. La guía de meteoros debe distinguir radiante de zona de cielo recomendada; no prometer ubicación exacta de un meteoro futuro. No instruir a mirar directamente al Sol mediante la cámara o visor sin protección certificada adecuada.
6. Mapas: capas de contaminación lumínica (VIIRS u otra fuente con fecha/atribución), estimación de Bortle solo si hay método validado, zonas de observación, elevación/relieve, horizonte y obstáculos cuando datos fiables estén disponibles. Nunca inferir seguridad de acceso, propiedad privada o permiso de visita a partir de la oscuridad.
7. Pronóstico: nubes totales y por capas, humedad, viento, temperatura, precipitación, visibilidad meteorológica, punto de rocío, hora dorada/azul, crepúsculos civil/náutico/astronómico, iluminación lunar, salida y puesta del Sol/Luna, hora y vigencia del pronóstico. Evaluar transparencia/seeing solo si hay fuente o metodología validada; no inferirlos como mediciones directas a partir de nubes.
8. Alertas: notificaciones locales y push FCM, anticipación configurable, evento en zona del usuario, prioridad, categorías, horarios silenciosos, favoritas, deep links, cancelación/reprogramación si cambian previsiones, deduplicación e idempotencia. No enviar alertas en vivo hasta configurar y probar permisos, canales Android, restricciones y preferencias. No prometer entrega exacta del push.
9. Perfil: uso sin cuenta cuando sea viable, ubicación manual o GPS con permiso contextual, lugares guardados, privacidad, unidades, idioma, preferencias, temas nocturno/crepúsculo/diurno/rojo, movimiento reducido, ahorro energético y personalización de alertas.
10. Medios/3D: fotos con atribución, fondos ambientales en loop sin salto perceptible, parallax moderado, partículas, transiciones, modelos 3D de planetas, modo estático y optimización de carga. Considerar modo astrofotografía y guías de observación posteriormente; no prometer cámara de larga exposición sin confirmar capacidades del hardware.

## 7. Fuentes y motor científico

Investiga y registra cada proveedor en DATA_SOURCES.md antes de integrarlo. Usa estas referencias iniciales, no presupongas que una sola API cubre todo ni que sus términos son idénticos:

- NASA Open APIs: https://api.nasa.gov/ (APOD para contenido editorial, DONKI para fenómenos de clima espacial, NeoWs si corresponde; revisar endpoints y límites actuales).
- JPL Horizons: https://ssd-api.jpl.nasa.gov/doc/horizons.html — efemérides, consultas de referencia de Sol/Luna/planetas y objetos menores desde una ubicación concreta. Consulta las condiciones de acceso; evitar miles de consultas personalizadas innecesarias; validar el motor propio con fixtures de referencia.
- NASA/JPL datos de objetos menores: https://ssd-api.jpl.nasa.gov/ — evaluar APIs específicas de aproximaciones y órbitas.
- NOAA SWPC: https://www.spaceweather.gov/content/data-access — pronósticos/índices geoespaciales, productos de auroras y actividad solar. Kp por sí solo no garantiza auroras visibles en una localidad.
- IMO: https://www.imo.net/calendar/ — calendario de lluvias y tasas de referencia; verificar permiso de reutilización, no tratar ZHR como número garantizado de meteoros vistos por una persona.
- CelesTrak: https://celestrak.org/ — datos orbitales GP/OMM/TLE, evaluar propagación SGP4, frescura y licencia; previsiones de pases dependen de iluminación, elevación, geometría y fecha de los elementos.
- Open-Meteo: https://open-meteo.com/en/docs u otro proveedor meteorológico autorizado — consultar lat/lon, condiciones horarias; revisar licencia, cuota y términos comerciales vigentes. Usar predicciones como tales.
- Catálogos de estrellas y objetos (por ejemplo Gaia/ESA, Hipparcos y catálogos públicos con licencia y atribución verificadas); almacenar subset optimizado, aplicar movimiento propio/época de referencia cuando proceda.
- Datos de iluminación nocturna VIIRS/NOAA/NASA o proveedor autorizado: capa histórica con fecha, resolución y límites. No etiquetar mapa histórico como medición en tiempo real.
- Lanzamientos/ISS: evaluar fuentes oficiales y/o proveedores documentados (por ejemplo NASA y registros de lanzamientos). No hacer scraping indebido ni inventar API.

Define un contrato normalizado de proveedores y entidades. Como mínimo `AstronomicalEvent`, `CelestialObject`, `ObserverLocation`, `Ephemeris`, `ObservationWindow`, `WeatherForecast`, `VisibilityAssessment`, `DataProvenance`, `AlertPreference` y `NotificationJob` según las funcionalidades actuales. Considera ID estable, timestamps UTC, zona IANA al presentar, ubicación/precisión, fuente/URL, fecha de publicación y consulta, vigencia, unidad, versión de cálculo, calidad, incertidumbre y tipo de dato (observado, pronosticado, calculado, editorial, demo). Si no hay campo disponible, usar estado explícito de desconocido, no cero.

Reglas científicas y de personalización:
- UTC para almacenamiento; hora local según IANA del punto observado; cubrir cambios de fecha, zonas horarias, latitudes extremas y horario de verano. No calcular siempre a partir de la zona ajustada manualmente del teléfono.
- Distinguir coordenadas ecuatoriales RA/Dec de azimut/elevación topocéntricos; documentar sistemas, época, corrección atmosférica opcional y norte de referencia. No mezclar grados y radianes ni rotaciones del dispositivo sin pruebas.
- Mejor ventana según visibilidad geométrica, horizonte, oscuridad, Luna, nubosidad, magnitud del objeto y específicos del fenómeno. Con datos insuficientes mostrar «No disponible» o estimación parcial y explicar por qué. Aplicar criterios de cada tipo de evento, no una fórmula universal.
- AstroScore será un índice orientativo 0–100 de condiciones, no probabilidad de éxito ni dato oficial. Define y versiona metodología, ponderaciones transparentes, factores faltantes, validez y categorías. No mostrar un puntaje real hasta validar el modelo; inicialmente los valores son fixtures con etiqueta DEMO.
- Cálculos de alta frecuencia y orientación en dispositivo cuando sea viable; cachear efemérides/series antes de depender de red. No actualizar APIs externas por cada frame del mapa. TTL por fuente, backoff, timeouts, cache, circuit breaker si aporta valor y deduplicación. El servidor ingiere datos reutilizables periódicamente y distribuye resultados normalizados; evita consultar cada API por usuario/minuto. No denominar «tiempo real» una fuente que se actualiza con demora.
- GPS preciso solo con permiso explícito y necesidad; uso local preferente, redondeo/agrupación cuando sea suficiente, ubicación manual, revocación y eliminación accesible. No publicar coordenadas de usuarios ni enviarlas a proveedores sin necesidad y consentimiento adecuado. Evita ubicación permanente en segundo plano; no se requiere para empezar.

## 8. Seguridad, Firebase y repositorio público

El repositorio debe quedar público únicamente con archivos aptos para publicación. No incluyas credenciales, service accounts, tokens, llaves de firma Android, `.env` reales, configuraciones de entorno que expongan secretos, datos privados, logs sensibles o assets sin derecho de redistribución. `.env.example` solo con placeholders. Revisa `.gitignore`, historial y diff staged antes del primer push. Distingue configuración pública legítima de SDK Firebase de secretos de servidor; no confíes en ocultar una API key pública como mecanismo de autorización. Secret Manager o variables de entorno de servidor para claves privadas; Auth, App Check y reglas restrictivas para acceso.

Crea configuración local y reglas Firestore/Storage deny-by-default con acceso mínimo y pruebas de autorización, cuando corresponda. No abras reglas a lectura/escritura global por comodidad. Datos públicos normalizados separados de preferencias privadas; documenta colecciones, índices y TTL; usa emuladores antes de producción. FCM desde entorno confiable, no colocar claves de envío en cliente. No subir tokens FCM, datos GPS ni identificadores personales a analítica por defecto. Define derechos de exportación/eliminación y retención proporcional.

Documenta costo esperado por arquitectura, cuotas y puntos de gasto; añadir alertas de presupuesto/revisión antes de producción, que no equivalen a un límite estricto. No habilitar Blaze, Scheduler, servicios pagados, despliegues, compra de dominio ni publicar APK de producción sin autorización. No contratar suscripciones. La demo debe correr localmente gratis sin credenciales.

### GitHub

Mi intención es un repositorio público con el nombre elegido. Verifica cuenta autenticada y propietario antes de publicar. Comprueba nombre disponible y remotos actuales; si el repo ya existe, úsalo solo si es el destino confirmado, no lo sobrescribas ni destruyas historial. Si no hay repo y hay autenticación válida para mi cuenta, crea **uno público** con el slug acordado (por ejemplo, `gh repo create <slug> --public --source=. --remote=origin` cuando sea apropiado), inicializa Git si hace falta y realiza commits coherentes después de validaciones. No ejecutes force push. No inventes URL ni asumas que la creación/push funcionó: verifica remoto, visibilidad y rama. Si faltan autorización o autenticación, termina todo el trabajo local y explica cómo habilitar el paso. No añadas licencia de código arbitrariamente; propone opciones (MIT/Apache-2.0/u otra) para mi aprobación y aclara que assets/datos de terceros tienen términos separados. Un repo público no equivale por sí mismo a una licencia open source.

## 9. FASE 0 — entregables de esta sesión

- Inspección del entorno y plan inicial.
- Repositorio Git, estructura real de proyecto Flutter, dependencias mínimas verificadas, formato/lints, configuración de build, documentación anterior y templates sin secretos.
- Contratos de modelos y fuentes principales, repositorios fake con fixtures deterministas, manejo tipado de errores y capacidad de reemplazarlos por proveedores reales.
- Configuración local de Firebase/emulador y reglas iniciales documentadas, CI inicial y scripts reproducibles; no despliegue en nube.
- Sistema de diseño basado en `IDENTIDAD_VISUAL.md`: tokens cromáticos semánticos, escalas, tipografía, espaciados, temas y componentes reutilizables; usar assets autorizados o fondos temporales etiquetados. Escribir ADRs y roadmap.

## 10. FASE 1 — primera vertical funcional

Implementa y valida un inicio de alta fidelidad navegable a secciones base antes de expandirte. Esta es una primera demo ejecutable, no el producto final. Reproduce la composición de la identidad visual, no una página genérica.

- Pantalla de inicio adaptada a Android: hero inmersivo, cabecera con marca/ubicación/fecha/notificaciones, CTA «Explorar fenómeno», AstroScore radial segmentado, métricas, gráfica horaria con selección de hora, lista de próximos objetos, accesos rápidos, cinco tabs (Inicio, Eventos, Cielo, Mapas, Perfil).
- Estados visuales y navegación coherentes: rutas reales a eventos, detalle, herramientas Cielo/Brújula, mapas, alertas, perfil y pronóstico. En destinos aún no desarrollados, estado explícito «Vista preliminar / Demo» con controles funcionales pertinentes, no botones que simulen funcionalidad inexistente. Implementa detalle simple de evento alimentado por el mismo repositorio demo, cambio de hora que modifica coherentemente gráfica/métricas y un Tema rojo/movimiento reducido funcional.
- Fondos ricos y cinematográficos: si no hay loop autorizado, poster/animación ambiental procedural discreta como alternativa. Implementar el componente con soporte futuro de loop, fallback estático y pausa; no descargar material sin derechos ni dar por hecha la integración de 3D. Etiqueta la demo completa claramente (por ejemplo, banner discreto «Datos de demostración»). Las fixtures no son información actual de una localidad real.
- Soportar estados carga, error, vacío y offline; permisos solicitados en contexto cuando se implemente GPS real, no al abrir sin necesidad. No contactar APIs ni Firebase al abrir modo demo. Sin animaciones que bloqueen información, sin textos cortados, sin controles decorativos inutilizables. Considera distintos tamaños de pantalla y texto.
- Añade pruebas unitarias para contratos/estado y widget tests de inicio, tabs, detalle, selector de hora, estados y modos. Golden/screenshot tests si el entorno y fuentes reproducibles lo permiten. Verifica visualmente en emulador o captura real; si no hay emulador, dilo explícitamente y no alegues que observaste la UI.

## 11. Validación y cierre

Ejecuta lo que realmente esté disponible. Desde `apps/mobile/`, comprobar `flutter pub get`, `dart format --output=none --set-exit-if-changed .` (tras formatear y limitar si hay archivos generados), `flutter analyze`, `flutter test`, `flutter build apk --debug`. Si hay SDK Android y configuración de firma disponible, deja instrucciones para `flutter build apk --release` y `flutter build appbundle`; el AAB se usa para publicación según requisitos Android/Google Play vigentes; no presentar APK debug como release. Verifica también lint/tests del backend si creado. Los comandos se adaptan a la estructura real.

Comprueba Git diff, archivos staged, ausencia de secretos/artefactos privados, estado de pruebas y estado del árbol de trabajo. Actualiza `docs/PROJECT_STATUS.md` y el plan antes de cerrar. Si una prueba/build falla, diagnostica y corrige cuando sea factible; de lo contrario registra error exacto, causa probable y siguiente paso. No inventes resultados, endpoints, paquetes, versiones, APK, URL de repo ni capturas. No marques una fase como terminada si falta evidencia crítica.

Entrega por último un resumen breve con: arquitectura y decisiones tomadas, estructura creada, funcionalidades realmente operativas, archivos AGENTS/documentación, comandos ejecutados y resultado, ubicación del APK si existe, URL verificada del repositorio público si se creó, bloqueos/requisitos pendientes y la siguiente fase recomendada. Detente tras las fases 0–1 y no intentes implementar todo el roadmap en una sesión. El resultado esperado es una base sólida y una primera app visualmente excepcional, demostrable, comprobable y preparada para crecer sin reescrituras.
