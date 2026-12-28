# ASTRAVELA — Identidad visual V2.0 (archivada)

> **Obsoleta desde la fase 9.** La única fuente de verdad visual activa es [`IDENTIDAD_VISUAL_V2.md`](IDENTIDAD_VISUAL_V2.md), versión 2.2. Este documento se conserva solo como historial y no debe combinarse con V2.2.
## Sistema de diseño · V2.0 · 2026-12-28

**Estado:** documento basado en el nuevo diseño que el propietario ha elegido como definitivo (Stitch/Gemini). Los criterios de adaptación a Flutter y las decisiones pendientes se distinguen de los valores explícitos de la maqueta.

**Finalidad:** fuente de verdad visual para la fase 9 y las siguientes fases de Astravela. Sustituye la identidad visual anterior; no es una capa adicional de estilos ni un prompt para iniciar implementación por sí solo.

**Referencias entregadas por el propietario:**

- `Texto pegado(3).txt`: HTML/Tailwind de la pantalla Observatorio, con configuración de tokens, estructura, jerarquía y estados de selección.
- `image(20261228-071933).webp`: composición de cinco pantallas (Observatorio, Mapa Estelar, Contaminación Lumínica, Telemetría NASA y Calendario Celeste).
- Especificaciones de Gemini sobre paleta, materiales y familias tipográficas, transcritas al presente documento.

El HTML es la referencia de mayor precisión para Observatorio; las otras cuatro pantallas están documentadas a partir de la composición visual, no de su código completo. En caso de conflicto con el diseño anterior, prevalece esta versión para toda decisión estética. Los contratos de dominio, reglas científicas, privacidad, accesibilidad, pruebas y límites de proveedores vigentes siguen aplicando.

---

## 1. Dirección creativa

### Concepto: observatorio de campo contemporáneo

Astravela debe sentirse como un instrumento científico de observación nocturna, unido a una publicación astronómica editorial de alta calidad. La estética nace de las estaciones de observación, los atlas celestes, la instrumentación de precisión y la composición tipográfica de una revista científica. La belleza se construye mediante proporción, tipos, contraste, ritmo, alineación y datos legibles, no mediante adornos futuristas.

La interfaz es **rica, sobria y precisa**: no es minimalista en funciones ni vacía en contenido, pero tampoco presenta toda la información al mismo tiempo. Cada pantalla tiene un objetivo principal claramente reconocible y revela información adicional al seleccionar un objeto, abrir un detalle o desplazarse.

- Base obsidiana casi negra para uso nocturno.
- Latón estelar cálido, reservado para protagonismo, selección y valores prioritarios.
- Encabezados serif editoriales de carácter distintivo.
- Datos técnicos monoespaciados, claros y organizados.
- Bandas de borde a borde, separadores finos y cuadrícula disciplinada.
- Fotografías astronómicas, cartografía y visualizaciones cuando aporten información.
- Interacción silenciosa, directa, precisa y sin efectos visuales innecesarios.

### Reglas de marca

- Nombre comercial de trabajo: **Astravela**. «Astraea» es el nombre visible en el prototipo, no una solicitud de renombrar la app ni su paquete Android.
- Escribir Astravela en interfaz y documentación. Reservar ASTRAVELA en mayúsculas para encabezados de marca cuando corresponda; no inventar una nueva grafía o logotipo.
- Idioma principal de la interfaz: español; nombres científicos, catálogos y siglas conservan su significado original.
- Tono: informativo, natural, especializado cuando es útil, sin promesas de precisión no demostradas ni lenguaje publicitario.

### Estética anterior que queda descartada

No reutilizar tarjetas flotantes con esquinas muy redondeadas, glassmorphism, sombras, degradados azules/violetas decorativos, neón, partículas superpuestas a texto, resplandores volumétricos, barras de navegación en píldoras flotantes, indicadores gigantes puramente ornamentales, composiciones genéricas de dashboards ni fondos animados que compitan con las lecturas. No mezclar estilos antiguos con los nuevos.

El modo nocturno oscuro es el lenguaje base. Los fondos en bucle de estrellas/cielos considerados en una etapa anterior no son un requisito de esta dirección final: solo podrían incorporarse como experiencia expresamente aprobada y opcional, fuera de las bandas de telemetría y sin afectar legibilidad, consumo ni movimiento reducido.

---

## 2. Tokens de color y materiales

Valores extraídos del HTML y la especificación del propietario. Usar tokens semánticos centralizados, nunca hexadecimales dispersos por las pantallas.

| Token semántico | HEX / RGBA | Uso |
|---|---|---|
| `surface` | `#07080C` | Fondo base, navegación, áreas de respiro, lienzo astronómico |
| `surfaceBandA` | `#0B0D13` | Banda principal, selección de fila, bloques alternos |
| `surfaceBandB` | `#0E1118` | Matrices métricas, bandas técnicas alternas |
| `primary` / `stellarBrass` | `#D4B475` | Latón estelar: acción principal, estado activo, coordenadas/valores destacados, selección |
| `onPrimary` | `#07080C` | Contenido sobre una acción con fondo latón |
| `onSurface` | `#F2EFE9` | Texto principal marfil |
| `onSurfaceMuted` | `#9A968E` | Etiquetas, información secundaria, unidades, notas |
| `outline` | `#25231F` | Contorno neutro cuando se requiera |
| `divider` | `rgba(212,180,117,0.14)` | Separación de bandas, filas, columnas y navegación |
| `statusInfo` | `#7AA2C7` | Indicador nominal, estado informativo, conexión o dato disponible |
| `onStatusInfo` | `#07080C` | Texto sobre fondo informativo sólido |
| `statusWarn` | `#C98A5B` | Atención, condiciones desfavorables, dato limitado o aviso |
| `onStatusWarn` | `#07080C` | Texto sobre fondo de advertencia sólido |

Equivalente ARGB aproximado de `divider` en Flutter: `0x24D4B475`.

- La información científica y de estado no depende únicamente del color; siempre incluir texto, símbolo o leyenda.
- Azul y naranja son estados semánticos, no una segunda paleta decorativa. No usar naranja para representar automáticamente peligro o azul para afirmar que una medición es correcta.
- Error, indisponibilidad, permisos y datos caducados se comunican con texto explícito y acción de recuperación cuando proceda. Mantener semántica consistente y contrastes verificados.
- Sin sombras ni elevación en bandas, paneles, barra inferior y listas. Sin textura global ni degradado artificial de las superficies.
- La alternancia de bandas establece la jerarquía. No convertir cada métrica en tarjeta independiente.

### Escala cartográfica Bortle

Paleta literal del prototipo. Es una escala categórica visual; no define por sí sola un modelo físico de SQM ni una conversión de radiancia a clase Bortle.

| Clase | Color |
|---:|---|
| 1 | `#0B1021` |
| 2 | `#162038` |
| 3 | `#1F3A52` |
| 4 | `#2E5948` |
| 5 | `#6E6A2C` |
| 6 | `#82561F` |
| 7 | `#9A401D` |
| 8 | `#A63A3A` |
| 9 | `#C9C5BD` |

Mostrar número y etiqueta de clase donde sea necesario; seleccionar color de texto contrastante con cada fondo. Ofrecer estado «sin datos» separado de las nueve clases. No asignar un color de clase a un píxel que carezca de datos confiables.

---

## 3. Tipografía

Tres voces diferenciadas. Corresponden a las familias declaradas en el código y a la intención editorial del propietario.

| Familia | Función |
|---|---|
| **Instrument Serif** | Titulares editoriales, títulos de fenómenos, nombres de objetos en listas, identificación principal de la sección |
| **Inter** | Interfaz, etiquetas, navegación, botones, descripción y explicaciones |
| **JetBrains Mono** | Coordenadas, horarios, magnitudes, porcentajes, azimut, altura, fechas compactas, unidades, telemetría y estados instrumentales |

Cargar las familias y pesos necesarios como recursos locales del proyecto, con licencias verificadas, para que la identidad no dependa de conexión a Internet. Evitar fuentes adicionales salvo necesidad justificada. No sustituir Instrument Serif arbitrariamente por una fuente sans serif.

### Escala tipográfica de referencia

Tomada del HTML. En Flutter, trasladar las magnitudes a píxeles lógicos como punto de partida y respetar el escalado de texto del sistema. El interlineado es la altura de línea objetivo, no una altura fija de contenedor.

| Token original | Familia | Tamaño / línea | Peso | Espaciado de letra |
|---|---|---|---:|---:|
| `display-lg` | Instrument Serif | 44 / 48 | 400 | -0.50 |
| `display-lg-mobile` | Instrument Serif | 32 / 36 | 400 | -0.25 |
| `headline-lg` | Instrument Serif | 34 / 38 | 400 | -0.25 |
| `headline-lg-mobile` | Instrument Serif | 28 / 32 | 400 | -0.20 |
| `headline-md` | Instrument Serif | 22 / 26 | 400 | 0 |
| `title-md` | Inter | 15 / 20 | 500 | 0 |
| `body-md` | Inter | 14 / 21 | 400 | 0 |
| `body-sm` | Inter | 12 / 18 | 400 | +0.10 |
| `label-lg` | Inter | 12 / 16 | 600 | +0.80 |
| `label-sm` | Inter | 12 / 14 | 500 | +1.00 |
| `mono-lg` | JetBrains Mono | 20 / 24 | 500 | -0.20 |
| `mono-md` | JetBrains Mono | 13 / 18 | 400 | 0 |
| `mono-sm` | JetBrains Mono | 12 / 15 | 400 | +0.20 |

- Cifras tabulares (`tabular-nums`; equivalente Flutter `FontFeature.tabularFigures()`) para que los valores cambiantes no desplacen columnas.
- Etiquetas de secciones: Inter, mayúsculas moderadas y tracking controlado. No convertir todos los textos a mayúsculas.
- Los títulos de objetos y fenómenos son serif; no todos los números científicos deben estar en serif.
- Tablas y telemetría: unidades junto a sus valores cuando sea posible, alineación coherente y signo visible. Permitir salto de línea si el dispositivo lo exige.
- No reducir todo el texto para imitar el tamaño aparente de las cinco miniaturas del collage. En el prototipo el lienzo de referencia mide 390 × 884; el diseño debe ser legible en dispositivos reales.

---

## 4. Cuadrícula, espaciado y geometría

| Token | Valor |
|---|---:|
| `gutterXs` | 4 |
| `gutterSm` | 8 |
| `gutterMd` | 12 |
| `gutterLg` | 16 |
| `gutterXl` | 24 |
| `section` | 32 |
| `pageMargin` | 16 |

- Retícula modular de 4 unidades. Margen lateral de texto y contenido habitual: 16.
- Las bandas ocupan el ancho disponible. Su contenido se alinea al margen; divisores horizontales pueden extenderse de borde a borde.
- Separador estándar: línea fina de 1 unidad lógica con `divider`. Indicadores de selección en listas/navegación: 2 unidades en latón.
- Geometría rectangular, radios 0 para bandas, filas, listas, contenedores, navegación y botones rectangulares. Los círculos se reservan para brújulas, estrellas y recursos de significado geométrico, no decoración de tarjetas.
- La matriz horizontal de tres columnas es apropiada para tres métricas breves. En compactos o texto ampliado refluye a dos/una columna o filas; nunca se recorta.
- Alturas dinámicas según contenido. 390 × 884 es una referencia del HTML, no una resolución obligatoria, un marco de iPhone que deba dibujarse ni una altura mínima rígida de aplicación.
- Respetar insets Android, barra real de estado y navegación del sistema, corte de cámara, orientación horizontal y teclado. No dibujar la hora, batería, 5G o marca de teléfono simuladas del HTML.
- Desplazamiento vertical natural. En pantallas con poco contenido, permitir espacio obsidiana libre en lugar de rellenarlo con elementos sin función. En tabletas ampliar composición con paneles útiles sin estirar lectura ilimitadamente.
- Aumentar objetivos táctiles a un mínimo de 48 × 48 píxeles lógicos, incluso si el icono es visualmente pequeño; mantener la estética mediante padding e hit areas.

---

## 5. Componentes transversales

### Encabezado instrumental

Encabezado bajo y horizontal, sin gran logotipo repetido. Etiqueta de sección o estación a la izquierda; hora, contexto geográfico, métrica o control prioritario a la derecha. Una regla inferior separa del contenido. En dispositivos estrechos, organizar información en dos líneas.

La estación permite cambiar la localidad explícitamente. Las coordenadas solo se muestran cuando sirven al usuario y provienen de la situación autorizada; no publicar GPS, registrarlo en logs ni incluirlo en capturas de evidencia.

### Banda editorial

Etiqueta pequeña arriba, titular serif de 28–32, metadatos útiles debajo; fondo A o base, padding de 16 horizontal y 24 vertical en el bloque principal. Sin caja flotante. Añadir fotografía solo cuando sea relevante al contenido.

### Matriz instrumental

Dos o tres columnas con regla interna de 1 unidad; etiqueta Inter, cifra Mono y una nota inferior de una o dos líneas. Mantener una secuencia de lectura lógica. Para dato desconocido mostrar «No disponible» o raya más explicación, nunca cero, porcentaje arbitrario ni una medición inventada.

### Lista técnica / cronología

Filas a ancho completo. Cuerpo principal serif para nombre del fenómeno/objeto, metadatos Mono secundarios, valor/hora a la derecha. Padding de 16 horizontal y 12 vertical como referencia. Divisores finos. Selección: fondo A y regla vertical de latón de 2 unidades a la izquierda; preservar espacio equivalente en filas no seleccionadas para evitar desplazamientos. La fila completa es interactiva si abre detalle.

«Seleccionado», «en curso», «visible», «favorito», «recordatorio programado» y «evento próximo» son estados diferentes. La regla de selección del prototipo no convierte científicamente un objeto en «ACTIVO».

### Navegación, botones y controles

- Iconos lineales de trazo consistente, cercanos al lenguaje Material Symbols Outlined del HTML. Sin ilustraciones multicolor en navegación.
- Acción primaria: texto/icono latón sobre fondo oscuro o, si necesita mayor énfasis, fondo latón con texto obsidiana. Acción secundaria: texto Inter o icono con borde fino, sin sombra.
- Barra de navegación inferior plana, fondo base, divisor superior fino, cinco destinos de ancho equilibrado. Estado activo: latón y regla superior de 2 unidades; inactivos: texto secundario. El icono activo puede tener variante rellena cuando sea coherente.
- Preferir controles rectangulares o lineales, no chips y botones redondeados generalizados. Pestañas con subrayado o regla.
- Menús, ajustes, hojas de detalle y diálogos: mismo fondo y divisores; cierre y gesto atrás claros; sin blur de fondo como recurso distintivo. Mostrar solo las acciones que correspondan al contexto.
- Esqueleto de carga con bandas estáticas o animación discreta; estado vacío, error y offline con texto comprensible y reintento cuando exista.

### Microinteracciones

Valores del HTML: cambio de estado **90 ms**, curva ease-out; transición de banda **160 ms**, curva equivalente a cubic-bezier(0.2, 0, 0, 1); sin retraso decorativo. Mantener selección, navegación de pestañas y apertura de inspectores fluidas, sin revelar datos con animaciones largas. Los cambios continuos de coordenadas deben actualizar texto sin parpadeos ni reconfigurar todo el layout.

Con movimiento reducido, usar transiciones instantáneas o una transición mínima; detener animaciones decorativas. No reemplazar el movimiento real del mapa por efectos que cambien la interpretación de los datos.

---

## 6. Arquitectura visual de las cinco pantallas

### 6.1 Inicio / Observatorio — referencia HTML precisa

**Propósito:** entender rápidamente las condiciones locales y qué observar en las próximas horas.

Orden de lectura de arriba hacia abajo:

1. **Estación activa:** contexto de localidad (Montemorelos, NL aparece como ejemplo en la referencia), con marca de estación y LST a la derecha si el tiempo sidéreo local está calculado y validado. Si falta LST, no estimarlo a partir del reloj; mostrar contexto horario válido o estado no disponible. Mantener acceso discreto para cambiar ubicación, abrir ajustes y alertas.
2. **Banda A — estado del cielo:** etiqueta «CALIDAD DEL CIELO · BORTLE», estado textual a la derecha; titular serif de 32, p. ej. «Clase 3 · Cielo rural» como dato ilustrativo; después regla interior y dos celdas «VENTANA ÓPTIMA» (Mono 20 latón) y «SQM CENIT» (Mono 13). No afirmar que los valores de la imagen pertenecen a la localidad real.
3. **Banda B — matriz de tres métricas:** seeing, transparencia y Luna según el modelo visual. Si no existen fuentes validadas para seeing o transparencia, usar «No disponible» explícito o sustituirlas por métricas meteorológicas respaldadas (p. ej. nubosidad y humedad) con su etiqueta correcta. No inferir una medición de seeing a partir de humedad. Iluminación lunar y ocaso se obtienen del motor validado, con precisión y contexto temporal correspondientes.
4. **Tránsitos/lista de observación:** encabezado técnico con conteo coherente con los datos; filas con nombre serif de 22, metadatos pequeños (altura, magnitud si disponible, categoría) y hora/countdown a la derecha. Solo listar tránsitos si el cálculo realmente corresponde al paso por meridiano, o renombrar la sección a «Objetos para observar» si se ordena por ventana u otro criterio.
5. Espacio oscuro suficiente hasta la navegación si no hay más contenido. Accesos a pronóstico detallado, brújula, alertas y agenda deben seguir disponibles mediante el contexto apropiado, sin introducir un mosaico de tarjetas.

**Advertencias sobre datos del ejemplo:** M42, M31, NGC 2237 y M13 son ejemplos del HTML, no evidencia de que existan ya en el catálogo local. La afirmación sobre oposición de Júpiter y las horas del HTML tampoco son datos verificados para el dispositivo. Usar realmente los objetos soportados por el repositorio. SQM/Bortle solo con fuente y metodología adecuadas. Ventana estimada, condiciones observadas y pronóstico no son equivalentes.

**Interacción:** tocar una fila selecciona y abre o muestra detalle con datos, condiciones y acción de localizar (si elegible). El estado seleccionado no reemplaza el estado astronómico. Cambiar estación recalcula y actualiza la información existente mediante los controladores, no mediante llamadas por rebuild.

### 6.2 Mapa / Bóveda celeste — referencia visual

**Propósito:** identificar objetos celestes y orientar al usuario.

- Encabezado compacto «BÓVEDA CELESTE», coordenadas AZ / ALT, tiempo y controles de orientación/simulación según interacción existente.
- Área principal de mapa estelar oscuro: estrellas con jerarquía visual coherente con magnitud, retícula tenue, horizonte, cardinales, constelaciones/figuras disponibles y líneas finas. Latón para el objeto seleccionado y acentos discretos.
- Visualización científica procedente del motor y catálogo activos, no imagen fija; preservar pan, zoom, simulación temporal, búsqueda, capas, lista accesible y seguimiento físico opt-in.
- Franja de accesos a constelaciones/objetos disponibles, con selección de latón.
- Inspector inferior: etiqueta técnica, nombre serif del objeto o constelación, metadatos en columnas (RA/DEC con su marco/época; magnitud, catálogo, distancia cuando esté disponible), descripción, acciones contextuales para localizar con brújula.
- Los datos «Orión», «Rigel», coordenadas y texto de la composición son ejemplos. Identificar claramente catálogo, marco, época, horizonte y figuras educativas; no inventar límites oficiales ni posiciones.
- Si sensores no están disponibles, mantener control manual y estado claro. Orientación magnética/verdadera, precisión limitada y seguimiento activo deben conservarse. No perder bloqueo de guía solar ni restricciones científicas existentes.
- La brújula comparte diseño: rosa instrumental con líneas de medición, AZ/ALT en Mono, indicadores de desviación y calidad con texto; nada de brújula decorativa gigante que oculte los controles.

### 6.3 Bortle / Cartografía de contaminación lumínica — referencia visual

**Propósito:** comprender la oscuridad del cielo local y comparar lugares de observación.

- Encabezado «CARTOGRAFÍA DE LUMINANCIA» y titular «Escala Bortle»; lectura local a la derecha solo si existe con procedencia suficiente.
- Mapa protagonista con capas de contaminación lumínica y marcadores discretos. La escala del prototipo usa las nueve clases especificadas en tokens.
- Leyenda visible debajo del mapa: bandas numeradas 1–9, clase local/seleccionada y estado sin datos.
- Tabla de sitios cercanos con columnas de lugar, clase y SQM cuando exista. Distancia/dirección solo si se calcula desde la estación seleccionada.
- Destacar estación propia en latón. Acceso a detalle del sitio y mapa; indicar año, resolución, fuente o fecha del conjunto de datos, incertidumbre y naturaleza estimada.
- Usar únicamente cartografía que tenga licencia y atribución verificadas y datos realmente disponibles. No dibujar polígonos arbitrarios ni afirmar que una estimación de radiancia satelital mide directamente SQM cenital o clase Bortle. Si esta pantalla está aún incompleta en la fase anterior, mantener estados explícitos y no inventar mapas ni lugares.
- Las capas de fecha, nubosidad o modelo no deben confundirse entre sí. La posición exacta no se comparte por defecto ni se envía a otros servicios sin las reglas de privacidad aprobadas.

### 6.4 NASA / Observación en contexto — referencia visual

**Propósito:** consultar contenido astronómico y datos de misiones, sin confundir información del espacio con condiciones locales de observación.

- Composición editorial: fotografía astronómica a ancho completo arriba, relación de aspecto estable y recorte no destructivo cuando sea posible. Debajo, fuente/fecha y título serif, descripción breve y enlace/atribución de créditos.
- El ejemplo muestra APOD (Acantilados Cósmicos de Carina); no usar ese texto ni una imagen inventada como contenido del día. Mostrar fecha real de publicación, crédito y tipo de medio. Si la imagen no se carga, mantener un estado sobrio; si es vídeo, representarlo según el medio real.
- Banda «ISS» con cuadrícula de telemetría alineada (latitud, longitud, altura, velocidad, instante de referencia, proveedor y estado si disponibles). Distinguir datos medidos, calculados o estimados.
- Lista de objetos cercanos a la Tierra (NEO) con identificador, condición, distancia y unidades bien rotuladas, fecha de aproximación y fuente. No afirmar «peligroso» o «próximo» a partir de un número sin una definición respaldada.
- Diseño de la pantalla inspirado en publicaciones espaciales, no imita un producto oficial ni debe sugerir que Astravela está afiliada a NASA.
- APOD, ISS y NEO visibles en el diseño constituyen objetivo de producto, no prueba de una integración existente. Si aún no existen adaptadores aprobados, mostrar contenidos no disponibles y explicación. No introducir endpoints, claves, scraping, cuentas o consumo de pago durante una fase puramente visual.

### 6.5 Agenda / Calendario celeste — referencia visual

**Propósito:** planificar fenómenos y administrar recordatorios.

- Encabezado técnico «EFEMÉRIDES Y TRÁNSITOS», título serif «Calendario Celeste», zona horaria empleada, sin fijar manualmente «UTC-6».
- Franja de meses navegable con mes activo subrayado en latón. Permitir desplazamiento horizontal y navegación accesible.
- Cronología agrupada por período con total real de eventos. Fecha y hora Mono a la izquierda; título serif y contexto del fenómeno a la derecha; indicador discreto de estado/recordatorio si tiene significado.
- Al pulsar un evento se accede a detalle: definición, hora local y zona IANA, visibilidad/limitación según localidad, datos y fuentes, ventana/rumbo si existen, acciones de brújula y recordatorio cuando sean válidas.
- Mantener las notificaciones locales existentes, edición, cancelación, preferencias y deduplicación; no prometer notificación de eventos todavía no soportados. Una lluvia de meteoros de calendario de referencia no equivale a visibilidad local calculada.
- Los fenómenos de la maqueta (p. ej. ocultaciones, conjunciones o pasos de ISS) son referencias visuales; no poblar la agenda con esos valores hasta disponer de cálculos/proveedores validados.

---

## 7. Navegación: referencia y continuidad funcional

La nueva maqueta muestra exactamente cinco destinos principales: **Inicio · Mapa · Bortle · NASA · Agenda**. Ese es el patrón visual preferido de este documento, pendiente de confirmar el cambio de arquitectura de navegación respecto a las cinco pestañas existentes.

| Destino de la maqueta | Funcionalidad asociada |
|---|---|
| Inicio | Observatorio, localidad, condiciones y planificación |
| Mapa | Planetario Cielo y acceso contextual a brújula |
| Bortle | Cartografía de contaminación lumínica y sitios |
| NASA | Contenido astronómico y telemetría, sujeto a disponibilidad real |
| Agenda | Eventos, calendario, favoritos y recordatorios |

No eliminar funciones o rutas preexistentes para encajar el diseño. Si perfil/ajustes y alertas dejan de ser pestañas, ubicar accesos visibles, consistentes y accesibles en estación/encabezado o agenda según convenga; pronóstico y brújula mantienen rutas dedicadas. Conservar deep links, navegación Atrás, estado de tab, favoritos, red mode, movimiento reducido, estado de permisos, caché y flujo de alertas.

La forma exacta y ubicación definitiva de esos accesos secundarios, así como si se adopta la barra completa desde la fase 9 o se migra gradualmente, deben confirmarse con el propietario. No crear una pestaña sin salida ni sustituir una función real por un placeholder sin aprobación.

---

## 8. Pantallas y estados no incluidos en la maqueta

Son parte del mismo sistema, aunque no existe todavía una referencia visual completa para ellos:

- Pronóstico: banda de resumen + serie horaria plana, unidades, selector de hora y métricas sincronizadas. No recuperar el viejo panel de tarjetas ni el AstroScore como protagonista sin decisión explícita.
- Detalle de evento/objeto: encabezado editorial, gráfico científico o fotografía pertinente, tabla de datos, fuentes, acciones contextuales.
- Alertas: cronología de pendientes/historial, estado de permiso, preferencias, badge discreto de no leídas y acción de prueba explícita.
- Perfil/ajustes/localidad: listas rectangulares, encabezados por grupos, valores claros, controles adecuados y estados de permiso.
- Brújula: lectura central de azimut/altura, referencias cardinales y orientación; calidad y contingencias siempre visibles.
- Onboarding, carga, vacío, error, offline: aplicar tipografía, margen, superficies y jerarquía sin inventar ilustraciones decorativas. Estados capturados/caducados y recuperación visibles.

Hasta contar con referencias propias para estas vistas, aplicar esta gramática visual de manera coherente y evitar decisiones llamativas no justificadas.

---

## 9. Ciencia, procedencia y honestidad visual

El diseño no reemplaza la validación del producto. El estado real del proyecto vigente en el repositorio al iniciar la fase 9 determina qué información puede mostrarse.

1. No copiar valores estáticos, fechas, ciudades, coordenadas ni estados de la maqueta a repositorios de producción. Las cifras ilustrativas son solo fixtures de diseño.
2. Distinguir **calculado**, **pronóstico**, **observado**, **dato de catálogo**, **estimado**, **en caché**, **caducado**, **referencia**, **DEMO** y **no disponible** según el dato. Mostrar etiquetas breves y detalles de procedencia contextual; no esconder límites en un documento externo.
3. Una clase Bortle, SQM, seeing, transparencia, objetivo arriba del horizonte o ventana óptima no garantiza una observación exitosa. No reemplazar AstroScore DEMO mientras no pase sus gates científicos.
4. Conservar el estado offline y datos locales científicamente válidos. No introducir dependencias de red a la tipografía o al diseño. Mantener sincronía de reloj, localidad, zona temporal y selección.
5. No afirmar seguimiento real, recepción de notificación, precisión angular, cobertura de datos, actualización instantánea ni licencia de proveedor que no se hayan comprobado.
6. Proteger coordenadas precisas, permisos, claves, tokens y configuraciones existentes según las reglas del repositorio. No simular configuración Firebase, telemetría o APOD como parte del rediseño.

---

## 10. Accesibilidad, modo nocturno y comportamiento

- Oscuro base no equivale al modo rojo: preservar el modo rojo existente como modo específico de observación, con semántica equivalente, colores adaptados a visión nocturna y contraste verificado. No introducir destellos blancos al cambiar rutas o modo.
- Mantener reducción de movimiento, semántica, orden de enfoque, etiquetas de iconos, lectura del mapa mediante lista accesible, estados de selección y enlaces comprensibles para TalkBack.
- Nunca comunicar una clase, alerta, permiso o selección solo por color. En Bortle y gráficos incluir números, nombres, formas o leyendas.
- Comprobar contraste de texto normal y de controles. Las líneas decorativas sutiles no deben ser el único indicio de un control accionable.
- No truncar datos críticos, especialmente horas, unidades, coordenadas, estados y acciones. Ajustar disposición con zoom de texto, pantallas compactas, tablet y paisaje.
- Para los gráficos celestes, evitar que etiquetas y elementos demasiado juntos se tapen; priorizar el objeto seleccionado y preservar el mapa manipulable.
- Rendimiento: las capas cartográficas y celestes no deben recalcular datos por puro cambio de tema o pintura; respetar los caches/controladores existentes. Animaciones no deben activar sensores, red ni cálculos innecesarios.
- Usar fotografías/medios con origen y créditos verificables. Sin recursos decorativos genéricos, imágenes innecesarias o interfaces de ciencia-ficción.

---

## 11. Traducción a Flutter: reglas para Codex

Esta sección establece criterios técnicos de aplicación futura, **no autoriza comenzar la fase 9 todavía**.

- Mantener Flutter, Riverpod, go_router y los contratos de dominio existentes. Rediseñar la capa de presentación; no reescribir el motor astronómico, notificaciones o GPS sin motivo funcional aprobado.
- Centralizar la paleta, colores Bortle, textos semánticos, escala tipográfica, espaciado, divisores, radios y tiempos de movimiento. Una extensión de tema o equivalente y un `TextTheme` coherente pueden representar los tokens.
- Crear/reutilizar componentes visuales comunes de estación, banda editorial, matriz métrica, fila técnica, tabs, barra inferior, inspector, estados y leyendas; evitar widgets duplicados por pantalla.
- Los tamaños y tokens del HTML son referencia visual; no copiar CSS/Tailwind, el marco de iPhone, su status strip o código JavaScript a Flutter. No usar WebView para emular el resultado.
- Gestionar colores de Material y estilos de componentes para evitar que defaults de elevación, tintes, ripple excesivo, esquinas redondeadas o barras estándar contradigan la identidad.
- Empaquetar fuentes localmente después de verificar licencias; sin descargar fuentes durante el arranque. Conservar alternativas legibles para caracteres no disponibles y respetar escalado del sistema.
- Mantener traducción, unidades, formateo local, formatos UTC/IANA según contexto, navegación tipada y estados de disponibilidad del repositorio.
- Si una fuente exacta o dimensión no funciona en un dispositivo, ajustar con criterio de jerarquía, accesibilidad y contenido; documentar la desviación en lugar de improvisar una identidad distinta.
- No añadir servicios, librerías, costes, credenciales ni permisos simplemente porque aparecen en una maqueta.

### Criterios de aceptación visual para cuando se ejecute la fase 9

- [ ] Las cinco vistas de referencia presentan una familia visual común y la pantalla de inicio reproduce estructura y jerarquía del HTML suministrado, con contenido real/explicado.
- [ ] Paleta, tipografías, reglas, geometría plana y ritmo espacial coinciden con V2; sin mezcla accidental con el sistema anterior.
- [ ] Las funciones existentes siguen operativas, incluidas rutas secundarias y red mode; las funciones futuras se distinguen claramente.
- [ ] Verificar captura individual por pantalla en tamaño de referencia aproximado de 390 × 884 y en al menos otra dimensión compacta; contrastar con las referencias individuales cuando estén disponibles.
- [ ] Validar Android real/emulador, landscape, tablet, escalas de texto 1.3× y 2×, TalkBack, offline y estados de carga/error. Registrar limitaciones de hardware real sin afirmar pruebas inexistentes.
- [ ] Mantener pruebas automáticas de regresión, formatter, analyzer, build APK, logs de errores y revisión de rendimiento en los dispositivos disponibles. Registrar evidencia objetiva y actualizar documentación del proyecto.
- [ ] Cada nueva etiqueta técnica o valor tiene significado, fuente o disponibilidad verificable, y cada control relevante funciona según su definición. Nada de datos ficticios presentados como reales.
- [ ] La selección se diferencia del estado científico y el color no es la única señal.
- [ ] Revisar que no se hayan introducido secretos, coordenadas sensibles, APK ni artefactos prohibidos al repositorio.

---

## 12. Decisiones abiertas y material adicional recomendado

La identidad visual queda definida con los materiales recibidos; no hace falta más información para usar este documento como guía. Para fidelidad detallada de la fase 9, sería especialmente útil recibir:

1. Exportaciones individuales, a resolución completa, de las cinco pantallas (sin bordes de Stitch, títulos de proyecto ni barras externas), y si es posible el HTML/CSS de cada una. Solo se recibió código de Observatorio; el resto son especificaciones inferidas del collage.
2. Referencias o diseños de estado expandido, detalle de evento/objeto, brújula, notificaciones, preferencias, pronóstico, localidad, errores/empty/offline y modo rojo. Si no existen, derivarlas de este sistema sin regresar al diseño viejo.
3. Confirmación sobre la navegación: si los cinco destinos de la nueva maqueta sustituyen formalmente los actuales y dónde ubicar perfil, ajustes y acceso a alertas.
4. Confirmación del alcance funcional de NASA/ISS/NEO, de acuerdo con el estado del repositorio y los proveedores disponibles. No condicionar el diseño a inventar estas integraciones.
5. Confirmación de que no se desea conservar el fondo celestial en bucle como recurso global (recomendación de esta V2: no incorporarlo en el diseño instrumental). La marca sigue siendo Astravela salvo decisión explícita.

**Instrucción de vigencia:** al colocar el documento en el proyecto, reemplazar la identidad visual anterior utilizando el nombre/ruta que el repositorio ya identifica como fuente de verdad (por ejemplo, `IDENTIDAD_VISUAL.md`). Si se archiva V1, marcarla como obsoleta y no usarla como fuente conjunta. Mantener el presente documento junto a las referencias aprobadas y no iniciar la fase 9 hasta que el propietario lo indique.
