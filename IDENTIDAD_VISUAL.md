# Identidad visual — Cosmic Observatory

**Proyecto:** aplicación móvil de astronomía (nombre pendiente; ASTRAL solo es el nombre de trabajo).  
**Versión:** 0.2 · propuesta para aprobación.  
**Alcance:** dirección de arte, pantalla de inicio y reglas visuales reutilizables. No es una implementación ni una propuesta de arquitectura definitiva.  
**Referencia editable previa:** https://www.figma.com/design/OWUQLMPD4RwtzCQ8njmVF1 (versión inicial; la integración de Figma alcanzó su límite y no se actualizó en esta iteración).

## 1. Concepto de marca

**Cosmic Observatory**: un observatorio astronómico de bolsillo con la inmersión de una experiencia cinematográfica y la precisión visual de una estación científica. Identidad original, sofisticada, rica en información y no minimalista. La riqueza reside en la instrumentación, las fotografías auténticas, la composición, la profundidad y el movimiento; no en adornos arbitrarios.

Principios: (1) ciencia antes que espectáculo cuando exista conflicto; (2) una acción importante claramente visible por pantalla; (3) la ubicación modifica la información, nunca la honestidad del dato; (4) transparencia sobre incertidumbre y fuentes; (5) gráficos científicos legibles, incluso con animación deshabilitada; (6) efectos ricos, pero adaptables al dispositivo; (7) accesibilidad y respeto a la visión nocturna.

No fijar todavía el nombre, logotipo final, dominios o identificadores de paquetes. El símbolo de marca provisional puede inspirarse en un horizonte, órbita inclinada y punto estelar, sin copiar otras marcas. Evitar estrellas genéricas, gradientes de arcoíris, estética de videojuego con neón excesivo, iconos emoji y superficies de vidrio que dificulten la lectura.

## 2. Tokens cromáticos

| Token | Color HEX | Uso |
|---|---|---|
| background.space | #050812 | Fondo de espacio profundo |
| background.night | #0B1221 | Superficie base |
| surface.instrument | #142137 | Tarjetas e instrumentos |
| border.technical | #263950 | Retículas, divisores, bordes |
| text.primary | #F1F5FF | Texto principal |
| text.secondary | #9FADC5 | Texto secundario |
| accent.navigation | #69D9FF | Acciones, selección y orientación |
| status.favorable | #78E2CE | Condiciones favorables |
| category.deepSpace | #AA96FF | Espacio profundo, nebulosas |
| category.celestial | #F4CB86 | Objetos y objetivos celestes |
| status.warning | #FF827F | Advertencias, condición adversa |
| category.solar | #FFAA70 | Actividad solar |

Separar categoría de fenómeno de estado de visibilidad. Acompañar color con etiqueta, forma o icono. El cyan no debe representar a la vez éxito, alarma y navegación. Botones de fondo claro usan texto oscuro, no blanco sobre cyan. Verificar contraste real sobre imágenes mediante scrims y pruebas de accesibilidad. Las tarjetas de texto sobre fotos deben tener un fondo que mantenga legibilidad aunque cambie el fotograma.

### Temas

- **Observatorio nocturno**: tema principal, fondo de cielo azul-negro, acentos cian y menta.
- **Crepúsculo**: iluminación ambientada cálida, transición gradual de las imágenes y acentos contenidos; mantener colores semánticos.
- **Diurno**: amanecer, cielo atmosférico, Sol y previsión nocturna; no simular estrellas visibles en pleno día como vista real.
- **Modo rojo**: interfaz de bajo brillo en rojo profundo, sin paneles blancos ni destellos; imagen desaturada/atenuada, controles legibles y estado indicado con formas y etiquetas. Manual y reversible.
- **Movimiento reducido / ahorro**: fondo fijo, instrumentos sin animación continua, mismos datos y controles. Respetar preferencias del sistema, ofrecer ajuste dentro de la app.

En todos los temas, conservar la jerarquía y colocación de los controles. No cambiar el significado visual según el fondo.

## 3. Tipografía y ritmo

Familias propuestas: Space Grotesk (marca, títulos, encabezados), Manrope (UI, navegación y textos), IBM Plex Mono (horas, magnitudes, azimut, elevación, coordenadas, unidades y escalas). Usar cifras tabulares donde las mediciones se actualicen. Verificar licencias al integrar fuentes y activos reales.

| Rol | Tamaño inicial (sp) | Peso |
|---|---:|---|
| Título principal | 32 | 700 |
| Título de evento | 26 | 700 |
| Encabezado de sección | 20 | 600–700 |
| Título de tarjeta | 16–18 | 600 |
| Texto normal | 14–16 | 400–500 |
| Secundario y etiquetas | 12–13 | 500 |
| Medición destacada | 30–40 | 500–700 |
| Etiqueta técnica / coordenadas | 11–14 | 500 |

Retícula: base 4 dp; márgenes laterales 20 dp; separaciones 8, 12, 16, 20, 24 y 32 dp. Bordes redondeados 12 (controles), 16–20 (tarjetas), 24 (hero). Controles principales con zona táctil de al menos 48 × 48 dp como objetivo de diseño. La tipografía debe escalar y el contenido debe poder crecer sin superponer elementos. No reducir contenido a texto ilegible para mantener una captura de pantalla fija.

## 4. Pantalla de inicio — referencia maestra

Diseño móvil base de 390 × 844 dp, ajustable; una pantalla vertical desplazable con navegación inferior fija y áreas seguras del sistema. Evitar esconder funciones críticas detrás de gestos o colocar el menú sobre texto. Orden de prioridad:

### A. Cabecera (0–105 dp aprox.)
- Marca provisional y símbolo pequeño, ubicación seleccionada con botón para cambiar, campana de notificaciones con indicador real si hay nuevas.
- La ubicación visible utiliza nombre de localidad, no la dirección exacta. Estado de permiso y última actualización disponibles en el selector, sin exponer coordenadas innecesariamente.
- Título contextual: «Tu cielo esta noche» / «Tu cielo ahora»; distinguir observación nocturna futura del estado actual.

### B. Hero de fenómeno (105–375 dp aprox.)
- Fotografía o fondo animado de cielo realista; oscurecimiento progresivo donde se ubica el texto.
- Categoría, título de fenómeno, fecha y ventana recomendada local, estado de visibilidad, CTA «Explorar fenómeno».
- Si hay varios fenómenos, mostrar el siguiente pertinente y permitir explorar los demás; no ocultar la tarjeta principal por un carrusel automático.
- Si no hay evento favorable, no inventarlo: mostrar objetos visibles, condiciones y próximo evento relevante con fecha.
- El fondo es editorial/ilustrativo salvo que sea realmente una vista del cielo calculada para el usuario. La fotografía no representa automáticamente las condiciones actuales.

### C. Condiciones de observación (375–535 dp aprox.)
- AstroScore circular segmentado con valor 0–100 y calificación textual. Puntaje compuesto orientativo, nunca probabilidad de ver un fenómeno ni porcentaje de certeza. Mostrar fundamento y las variables disponibles al abrirlo.
- Núcleos «Nubosidad», «Luna» (fracción iluminada), «Oscuridad» y, según los datos, viento/humedad. No confundir magnitud de Luna con visibilidad de evento.
- Hora de actualización y enlace a condiciones detalladas.

### D. Visibilidad por hora (535–680 dp aprox.)
- Gráfica con eje temporal local explícito, línea y sombreado suave de calidad prevista, selección de hora, intervalo recomendado y marcador «Ahora». Si no hay datos, mostrar huecos en lugar de interpolar falsamente; distinguir pronóstico y observación.
- Al pulsar una hora, actualizar los datos de esa hora y la recomendación de forma coherente; no cambiar la fecha sin indicarlo.
- Resolución visual cómoda: etiquetas legibles, escalas explicadas, texto alternativo o vista lista accesible.

### E. Próximos objetos y fenómenos (680 en adelante, desplazable)
- Tarjetas diferenciadas con foto/miniatura 3D, fecha/hora y nivel de pertinencia local, clase del objeto, altitud/rumbo cuando hay cálculo válido. «Júpiter» puede tener esfera realista, magnitud aparente y elevación; satélites muestran ventana, duración y visibilidad estimada; lluvias radiante y mejores horas.
- Sección de «Explorar cielo»: mapa estelar, buscador con orientación, mapa de cielos oscuros, agenda y alertas.
- Sección opcional de fuentes y noticias científicas separada del calendario observacional; artículos no deben confundirse con sucesos visibles localmente.
- Navegación: Inicio, Eventos, Cielo, Mapas, Perfil. Tab activo inequívoco; etiquetas e iconos consistentes. Campana abre alertas; CTA del evento abre detalle; AstroScore abre pronóstico; objetos abren ficha y guía.

La maqueta utiliza exclusivamente datos ficticios de presentación, no predicciones astronómicas de Montemorelos. Todos los datos reales deberán llevar unidad, contexto temporal y fuente o derivación cuando corresponda.

## 5. Materiales, composición y movimiento

### Fotografía y fondos inmersivos
- Paisajes reales de cielo nocturno, Vía Láctea, constelaciones, meteoros, auroras, planetas o amaneceres según la experiencia. Preferir fotografía científica o realista con derechos verificados y crédito cuando corresponda. No atribuir imágenes de IA a NASA u otros observatorios.
- Bucle ambiental recomendado: 16–30 s sin saltos apreciables, movimiento muy lento de estrellas, nubes suaves y parallax discreto solo en modo ambiental. Evitar meteoros cada pocos segundos si se confunde con una visualización real.
- El fondo puede cambiar por franja local (día/crepúsculo/noche), fenómeno seleccionado o condición, etiquetado si es ilustrativo. Mantener un fotograma estático y contraste constante. No usar audio automático.
- Separar capa ambiental de capa científica; la vista del mapa estelar debe mostrar posición calculada, no una grabación estética. No usar efectos atmosféricos ficticios en guías de orientación.

### Planetas y visuales 3D
- Esferas y materiales físicamente verosímiles, textura y terminador coherentes, rotación pausada al abrir fichas, cámara interactiva explícita en modo exploración.
- Siempre distinguir representación artística, tamaño aparente y modelos a escala. No presentar la posición/iluminación visual como actual si no está calculada.
- Reemplazo por imágenes optimizadas si el dispositivo no mantiene fluidez. Evitar 3D continuamente activo en todo el inicio.

### Cristal, iluminación, partículas
- Tarjetas con fondos oscuros semitransparentes, bordes técnicos finos, brillo local solo en selección, gradientes suaves y scrim. Superficies opacas cuando se necesite contraste.
- Partículas sutiles en fondos o transiciones; no detrás de datos densos ni superpuestas a indicaciones de brújula.
- Iconografía lineal coherente, trazos constantes, variantes seleccionada y deshabilitada. No usar caracteres emoji como iconos de interfaz.

### Animación de interfaz
| Interacción | Comportamiento de referencia | Duración inicial |
|---|---|---:|
| Pulsación | Respuesta visual y háptica opcional | 80–160 ms |
| Selección de tab/filtro | Realce y transición corta | 180–240 ms |
| Abrir detalle | Expansión visual del hero, conservar contexto | 280–420 ms |
| AstroScore | Rellenar arco al cargar/cambiar valor; no fingir progreso | 450–750 ms |
| Gráfica | Revelación inicial, actualización de marcador | 250–450 ms |
| Abrir objeto 3D | Aproximación y rotación suave | 450–700 ms |
| Cambio ambiental | Fundido suave entre escenas | 650–1000 ms |

Son objetivos de diseño ajustables, no requisitos rígidos de implementación. En brújula y planetario, suavizar lecturas sin retraso molesto ni oscilaciones; mostrar estado de sensor/calibración. La guía prevalece sobre animaciones decorativas. Pausar animaciones fuera de vista, en segundo plano y en ahorro de energía. Comprobar rendimiento en dispositivos Android de diferentes gamas. Las notificaciones y pantallas de error nunca deben destellar de manera agresiva.

## 6. Componentes visuales a estandarizar

- HeroAstronómico: fotografía/poster, categoría, ventana, estado, acción; variantes sin fenómeno, no visible, futuro, activo, finalizado.
- AstroScoreGauge: indicador circular, número, texto, detalle de factores y estado desconocido.
- MetricCard: icono, título, valor, unidad, contexto, actualización, ausencia.
- VisibilityChart: ejes, intervalo, cursor, leyenda, datos faltantes y resumen accesible.
- EventCard: tipo de fenómeno, fecha/hora local, etiqueta de estado, miniatura, acción.
- CelestialObjectCard: objeto, icono/representación, coordenadas o posición calculada, acción localizar.
- CompassInstrument: azimut respecto al norte verdadero, orientación del dispositivo, elevación, diferencia, calibración, señal de objetivo y alternativa manual; no usar magnetómetro como única fuente de orientación sin considerar precisión.
- SkyMap / Planetarium: retícula, horizonte, puntos cardinales, catálogo real, zoom, control de tiempo, búsqueda, capas y constelaciones; diferenciar modo tiempo real de simulación.
- DarkSkyMap: mapa geográfico, leyenda de iluminación y fuente de capa, atribución, hora/fecha, ubicación; no prometer exactitud local sin datos suficientes.
- AlertBadge / NotificationRow: nueva, leída, programada, deshabilitada; mostrar fenómeno, localidad y hora real.
- BottomNavigation, TopBar, LocationSelector, PrimaryButton, SecondaryButton, FilterChip, Toggle, SourceFooter, EmptyState, ErrorState, Skeleton y OfflineBanner.

Estados obligatorios: normal, presionado, seleccionado, deshabilitado, enfoque, carga, sin datos, datos obsoletos, sin conexión, permiso de ubicación denegado, sensor no disponible y error recuperable. Para alerta o seguridad relevante, texto explícito además del color. No sustituir los datos ausentes por 0. Mantener navegación y datos previamente almacenados disponibles cuando sea posible.

## 7. Extensión de la identidad al producto

- Eventos: composición editorial con fotografía distintiva por tipo, calendario y filtrado, agrupación «Hoy», «Esta semana», etc.; acciones de alerta, detalle y visibilidad local.
- Detalle: hero específico, fecha/hora local, sección «Desde tu ubicación», horizonte/azimut/elevación, gráfica, condiciones, fuentes y acción «Localizar en el cielo». Para eclipses solares, indicaciones de seguridad validadas antes de producción.
- Cielo: mapa a pantalla completa, controles de capa y tiempo discretos, panel inferior de objeto; priorizar precisión y legibilidad por encima de efecto visual.
- Brújula: instrumento de alta legibilidad con valores grandes, indicadores de dirección/elevación y aviso de calibración; orientación del usuario y objetivo diferenciados.
- Mapas: mapa cartográfico real cuando se implemente; escala de contaminación lumínica, capas, leyenda, atribución y puntos de interés.
- Alertas: tarjetas por relevancia y configuración por fenómeno; estados vacíos y alertas programadas claramente distinguidos.
- Perfil: privacidad, ubicación, temas, movimiento, unidades, idioma, fuentes y accesibilidad.
- Pronóstico: datos horarios, nubosidad, Luna, oscuridad, calidad del cielo, actualización, incertidumbre y fuente de predicción.

## 8. Lista de revisión antes de aprobar la identidad

- [ ] La pantalla inicial demuestra una identidad original, cinematográfica y científica coherente.
- [ ] Las fotos y fondos animados son claramente editoriales o se sustentan en datos reales cuando se etiquetan como tales.
- [ ] No hay datos simulados presentados como observaciones reales.
- [ ] Los acentos de color conservan su significado; hay etiquetas adicionales al color.
- [ ] La tipografía, los espacios y los controles funcionan con tamaños de texto mayores.
- [ ] La interfaz sigue siendo útil en ahorro, modo rojo y movimiento reducido.
- [ ] Las gráficas tienen escalas, unidades, hora/localidad, estado y fuentes cuando aplique.
- [ ] La navegación es consistente y cada acción principal tiene un destino definido.
- [ ] El nombre de la app sigue provisional hasta aprobación explícita.

## 9. Próxima fase (todavía no iniciada)

Después de aprobar esta identidad, convertirla en un sistema de diseño editable completo en Figma y usar la especificación visual como fuente para el futuro repositorio. En esa fase se definirán nombre de app, tecnologías, estructura, archivos de instrucciones para Codex (por ejemplo AGENTS.md), documentación técnica, reglas de datos/seguridad/estilo, pruebas y flujo de generación del APK. No se crea ni publica ningún repositorio en esta fase.
