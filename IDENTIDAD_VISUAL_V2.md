# ASTRAVELA — Identidad visual definitiva
## Sistema de diseño · V2.2 · 2026-12-28

**Estado:** documento basado en el nuevo diseño que el propietario ha elegido como definitivo (Stitch/Gemini). Los criterios de adaptación a Flutter y las decisiones pendientes se distinguen de los valores explícitos de la maqueta.

**Finalidad:** fuente de verdad visual para la fase 9 y las siguientes fases de Astravela. Sustituye la identidad visual anterior; no es una capa adicional de estilos ni un prompt para iniciar implementación por sí solo.

**Referencias entregadas por el propietario:**

| Pantalla | HTML original | Captura |
|---|---|---|
| Inicio / Observatorio | `Texto pegado(3).txt` | Primera pantalla del collage `image(20261228-071933).webp` |
| Mapa / Bóveda celeste | `Texto pegado(4).txt` | `image(20261228-073135).webp` |
| Bortle / Contaminación lumínica | `Texto pegado (2).txt` | `image(20261228-073141).webp` |
| NASA / Telemetría | `Texto pegado(5).txt` | `image(20261228-073149).webp` |
| Agenda / Calendario celeste | `Texto pegado (4).txt` | `image(20261228-073156).webp` |

- El archivo `Texto pegado (3).txt` (con espacio antes del paréntesis) es una copia idéntica del HTML de Bortle, no el de NASA. No confundirlo con `Texto pegado(3).txt`, que contiene Inicio.
- Los cinco HTML únicos comparten exactamente la misma configuración de colores, escalas, espacios, tipografía y animaciones en Tailwind. Se confirma así la unidad del sistema visual.
- Las capturas individuales tienen resolución de alrededor de 205–216 × 470–473 píxeles; son suficientes para la composición visual, no para mediciones definitivas al píxel. Los HTML usan un lienzo de referencia de 390 × 884.
- Especificaciones de Gemini sobre paleta, materiales y familias tipográficas, transcritas al presente documento.

Usar los cinco HTML entregados como referencia de geometría, materiales y estructura y las capturas como referencia de composición. Se verificó que el HTML de NASA contiene la misma configuración de tokens que los otros cuatro. Las adaptaciones a Flutter y a datos reales prevalecen sobre la reproducción literal de medidas y datos ilustrativos. En caso de conflicto con el diseño anterior, prevalece esta versión para toda decisión estética. Los contratos de dominio, reglas científicas, privacidad, accesibilidad, pruebas y límites de proveedores vigentes siguen aplicando.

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

### Escala cartográfica Bortle — reservada, no activa en fase 9

Paleta literal del prototipo. Es una escala categórica visual; no define por sí sola un modelo físico de SQM ni una conversión de radiancia a clase Bortle. La fase 8 confirmó que **no existe un modelo Bortle/SQM validado**. Mantener la escala como referencia de diseño futura, nunca aplicarla a celdas VIIRS ni reutilizar sus nueve segmentos con datos de radiancia. Mantener las cinco categorías y umbrales de radiancia relativa del proyecto, con leyenda, valores y unidades correctos. No alterar sus límites para que parezcan Bortle.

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
- Barra de navegación inferior plana, fondo base, divisor superior fino, cinco destinos de ancho equilibrado. Estado activo: latón y regla superior de 2 unidades; inactivos: texto secundario. El icono activo puede tener variante rellena cuando sea coherente. En los cuatro HTML se repite el mismo componente: cinco columnas, icono de referencia 15, etiqueta Inter 12/14, gap 4 y padding 8 vertical. Iconos de referencia Material Symbols: visibility, explore, contrast, satellite_alt y calendar_today, respectivamente. Adaptar tamaños y áreas táctiles según legibilidad.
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
2. **Banda A — condiciones de observación:** en la maqueta, etiqueta «CALIDAD DEL CIELO · BORTLE», titular serif de 32 y dos celdas «VENTANA ÓPTIMA» (Mono 20 latón) y «SQM CENIT» (Mono 13). En fase 9 conservar el diseño, cambiar a «CONDICIONES DE OBSERVACIÓN», usar un titular sustentado en condiciones disponibles (o «Datos no disponibles»); «VENTANA ESTIMADA» solo si el motor ya dispone de una ventana validada, y como segunda métrica una lectura real respaldada —p. ej. nubosidad/porcentaje o radiancia histórica de celda con sus unidades y año, si ya está disponible—. Mantener explícito el estado faltante de Bortle/SQM cuando se consulte. No usar AstroScore DEMO como evaluación real ni inventar una ventana combinada. No afirmar que los valores de la imagen pertenecen a la localidad real.
3. **Banda B — matriz de tres métricas:** seeing, transparencia y Luna según el modelo visual. Si no existen fuentes validadas para seeing o transparencia, usar «No disponible» explícito o sustituirlas por métricas meteorológicas respaldadas (p. ej. nubosidad y humedad) con su etiqueta correcta. No inferir una medición de seeing a partir de humedad. Iluminación lunar y ocaso se obtienen del motor validado, con precisión y contexto temporal correspondientes.
4. **Tránsitos/lista de observación:** encabezado técnico con conteo coherente con los datos; filas con nombre serif de 22, metadatos pequeños (altura, magnitud si disponible, categoría) y hora/countdown a la derecha. Solo listar tránsitos si el cálculo realmente corresponde al paso por meridiano, o renombrar la sección a «Objetos para observar» si se ordena por ventana u otro criterio.
5. Espacio oscuro suficiente hasta la navegación si no hay más contenido. Accesos a pronóstico detallado, brújula, alertas y agenda deben seguir disponibles mediante el contexto apropiado, sin introducir un mosaico de tarjetas.

**Advertencias sobre datos del ejemplo:** M42, M31, NGC 2237 y M13 son ejemplos del HTML, no evidencia de que existan ya en el catálogo local. La afirmación sobre oposición de Júpiter y las horas del HTML tampoco son datos verificados para el dispositivo. Usar realmente los objetos soportados por el repositorio. SQM/Bortle solo con fuente y metodología adecuadas. Ventana estimada, condiciones observadas y pronóstico no son equivalentes.

**Interacción:** tocar una fila selecciona y abre o muestra detalle con datos, condiciones y acción de localizar (si elegible). El estado seleccionado no reemplaza el estado astronómico. Cambiar estación recalcula y actualiza la información existente mediante los controladores, no mediante llamadas por rebuild.

### 6.2 Mapa / Bóveda celeste — referencia HTML y captura

**Propósito:** identificar objetos celestes y orientar al usuario.

- Encabezado compacto «BÓVEDA CELESTE», coordenadas AZ / ALT, tiempo y controles de orientación/simulación según interacción existente.
- Área principal de mapa estelar oscuro: estrellas con jerarquía visual coherente con magnitud, retícula tenue, horizonte, cardinales, constelaciones/figuras disponibles y líneas finas. Latón para el objeto seleccionado y acentos discretos.
- Visualización científica procedente del motor y catálogo activos, no imagen fija; preservar pan, zoom, simulación temporal, búsqueda, capas, lista accesible y seguimiento físico opt-in.
- Franja de accesos a constelaciones/objetos disponibles, con selección de latón.
- Inspector inferior: etiqueta técnica, nombre serif del objeto o constelación, metadatos en columnas (RA/DEC con su marco/época; magnitud, catálogo, distancia cuando esté disponible), descripción, acciones contextuales para localizar con brújula.
- Los datos «Orión», «Rigel», coordenadas y texto de la composición son ejemplos. Identificar claramente catálogo, marco, época, horizonte y figuras educativas; no inventar límites oficiales ni posiciones.
- Si sensores no están disponibles, mantener control manual y estado claro. Orientación magnética/verdadera, precisión limitada y seguimiento activo deben conservarse. No perder bloqueo de guía solar ni restricciones científicas existentes.
- La brújula comparte diseño: rosa instrumental con líneas de medición, AZ/ALT en Mono, indicadores de desviación y calidad con texto; nada de brújula decorativa gigante que oculte los controles.


**Detalle geométrico y de comportamiento extraído del HTML de Mapa**

| Región | Referencia de composición |
|---|---|
| Barra superior | Banda A, separador inferior de 1; bloque izquierdo con padding 16 horizontal / 8 vertical, etiqueta Inter 12 y lectura Mono 13 en latón |
| Controles | Franja derecha con celdas rectangulares separadas por líneas; `−15°`, `S`, `+15°`, Mono 12, padding 12 horizontal / 8 vertical |
| Lienzo | SVG de referencia 390 × 360, fondo obsidiana, sin borde de tarjeta; círculo centrado en (195,180), radio 160; anillos interiores de 108 y 54, retícula fina de latón al 14 %, diagonales al 8 % |
| Cardinales | Mono 10 en la maqueta, colocado alrededor del círculo; N y S incluyen azimut, E/O en laterales; permitir escalado/contraste y respetar la convención de proyección real |
| Selector | Banda B dividida en cuatro celdas iguales (Orión, Tauro, Géminis, Casiopea en el prototipo); 8 vertical / 4 horizontal, texto Mono 12, selección en latón, banda A y subrayado de 2 |
| Inspector | Banda A rectangular no modal, cabecera 16 × 12; etiqueta en latón, título Instrument Serif 28 / 32, identificación técnica alineada a la derecha |
| Lecturas | Dos columnas iguales en banda B, divisores de 1, padding 16 × 12; etiqueta Inter 12 y valor Mono 13 |
| Descripción | Fondo base, padding 16 × 12, Inter 14 / 21 secundario; contexto y créditos/fuente cuando sean pertinentes |

El campo estelar del HTML utiliza puntos de aproximadamente 1–2.8 unidades de radio y halos suaves reducidos a estrellas destacadas (5–10 unidades de radio en ese lienzo); líneas de asterismos no activos de 1 unidad con latón al 32 %; líneas activas al 65–90 % y grosor 1–1.2; nombre seleccionado en latón y demás en marfil secundario. Se permite este halo sutil y localizado como representación gráfica del objeto, no como iluminación decorativa de la interfaz. Priorizar representación de magnitud y selección inequívoca; colores estelares deben proceder del catálogo o marcarse como estilizados.

El prototipo gira el dibujo estático 15° a cada lado y vuelve al sur, actualiza la lectura de azimut y cambia el inspector al pulsar el selector o una constelación. En Astravela implementar esos controles mediante el controlador de cámara/orientación ya existente y las coordenadas recalculadas; no rotar artificialmente estrellas manteniendo un ALT fijo de 45° ni copiar coordenadas o puntos ilustrativos. Indicar si los botones se deshabilitan durante seguimiento físico o si al manipularlos se pasa claramente a modo manual. El control `S` expresa «centrar al sur» en la maqueta, no señal de seguimiento activo. Evitar invertir cardinales respecto a la proyección y a la convención científica que emplea la app.

El prototipo muestra datos de constelaciones (superficie en grados cuadrados, magnitud de su estrella más brillante, RA/DEC representativa). Las figuras existentes no equivalen a límites oficiales IAU; no introducir área, coordenadas de una constelación o una estrella identificada sin fuentes y sin especificar qué representa el número. Si un selector corresponde a una constelación no soportada por el catálogo o las figuras educativas, mantener la disponibilidad real, no añadir su geometría copiando el SVG.

### 6.3 Luz / Cartografía de contaminación lumínica — maqueta «Bortle», adaptación fase 8

**Propósito:** comprender la oscuridad del cielo local y comparar lugares de observación.

- Encabezado «CARTOGRAFÍA DE LUZ NOCTURNA» y titular «Radiancia nocturna» o «Luz nocturna»; lectura de celda a la derecha, si existe, con nW/cm²/sr y año 2024. Los textos «CARTOGRAFÍA DE LUMINANCIA» y «Escala Bortle» pertenecen a la maqueta, no son descripciones válidas de la capa disponible.
- Mapa protagonista con el MapLibre 0.5.0 real de la fase 8, base Natural Earth regional offline, capa EOG VIIRS 2024 y marcadores discretos. La escala de nueve clases pertenece a la maqueta: reservarla para un futuro modelo validado.
- Leyenda visible debajo del mapa: las cinco categorías relativas existentes, unidades nW/cm²/sr, área seleccionada y estado fuera de cobertura/sin datos. No usar etiquetas B1–B9.
- Tabla de lugares guardados y zonas potenciales de menor radiancia, con ubicación/nombre, radiancia de celda y distancia aproximada cuando exista; mostrar año y resolución. No introducir columnas de clase o SQM con valores ficticios, ni recomendaciones de seguridad, rutas, accesos o propiedad.
- Destacar estación propia en latón. Acceso a detalle del sitio y mapa; indicar año, resolución, fuente o fecha del conjunto de datos, incertidumbre y naturaleza estimada.
- Usar únicamente cartografía que tenga licencia y atribución verificadas y datos realmente disponibles. No dibujar polígonos arbitrarios ni afirmar que una estimación de radiancia satelital mide directamente SQM cenital o clase Bortle. Si esta pantalla está aún incompleta en la fase anterior, mantener estados explícitos y no inventar mapas ni lugares.
- Las capas de fecha, nubosidad o modelo no deben confundirse entre sí. La posición exacta no se comparte por defecto ni se envía a otros servicios sin las reglas de privacidad aprobadas.


**Detalle geométrico extraído del HTML de Bortle**

| Región | Referencia de composición |
|---|---|
| Cabecera | Banda A, margen 16 × 12, etiqueta «CARTOGRAFÍA DE LUMINANCIA», serif 28 / 32, sector local a la derecha con Mono 13 latón |
| Mapa | Lienzo de referencia 390 × 230, a ancho completo; sin radio, sin tarjeta; mapas reales con capas y leyenda correspondientes |
| Leyenda | Encabezado Banda A con padding 16 × 8; el prototipo tiene nueve segmentos Bortle; en fase 9 usar cinco segmentos de radiancia relativa reales, etiquetas/números Mono 12 y divisores verticales de 1; selección con regla inferior de 2 en latón |
| Sitios | Encabezado base, padding 16 × 8, título y radio consultado |
| Tabla | Tres columnas de referencia (adaptadas a Ubicación, Radiancia, Distancia/estado de cobertura); encabezado Banda A, texto Inter 12, padding de 8 vertical y 16 en primera columna / 12 en las siguientes |
| Filas | Base con divisores horizontales y verticales; primera celda Inter 14, segunda línea Mono 12; datos numéricos Mono 13, lectura alineada a la derecha, padding 12 vertical |
| Estación activa | Banda A, regla izquierda de 2 en latón, nombre y valor principal en latón |

El dibujo esquemático emplea cuadrados de 6 unidades para sitios secundarios; la estación activa es un núcleo de 8 dentro de un contorno cuadrado de 18, en latón; etiquetas Mono 9–10. Contornos finos en latón al 18 %, algunos discontinuos. Adaptar el lenguaje de marcadores al motor de mapas aprobado, con hit area accesible, agrupación si se requiere y contenido real. Las superposiciones semiopacas del SVG son **esquemáticas**, no un algoritmo cartográfico ni polígonos medidos; no reutilizar sus posiciones, clases ni supuestas curvas de luminancia como si fueran datos geoespaciales. Conservar los umbrales y cinco colores relativos del motor vigente; cualquier cambio de color debe preservar categoría/leyenda/contraste, nunca cambiar significado.

El prototipo muestra radio de 80 km y cinco emplazamientos. Presentar el radio realmente consultado, número real de resultados y datos fiables de cada sitio. Los ejemplos Rayones, Montemorelos, Cerro Prieto y Monterrey no constituyen lugares recomendados o verificados. No confundir color de una clase Bortle con un estado de red/alerta; conservar texto explícito y contraste (especialmente sobre clases 5–9).


**Contrato visual de continuidad — fase 8 completada**

- Referencia funcional: entrega `2bed207d44d44100f02206cc33ae1be6939d73bf`; `PROJECT_STATUS.md` actualizado 2026-12-28. Validación reportada: 86 tests Flutter, 5 backend y 4 Firestore Emulator, APK debug y AVD. No es validación de fase 9.
- Base Natural Earth 1:110m regional público dominio y capa EOG Annual VIIRS Nighttime Lights V2.2 `average_masked` 2024, CC BY 4.0, 300 celdas de 1° México + margen contextual agregadas desde origen de 15″. Mostrar atribución visible, resolución efectiva, año, fuente, unidades nW/cm²/sr y distinción celda agregada ≠ medición puntual. No afirmar cobertura mundial. El cero enmascarado/detección no prueba oscuridad total.
- Mantener MapLibre nativo funcional: pan, zoom, norte arriba, escala, búsqueda explícita, selección/recentrado, marcadores, encendido y opacidad de capa, leyenda y fuera de cobertura. La cartografía offline no manda coordenadas. No reemplazarla por una ilustración ni sumar un proveedor de tiles.
- Mantener selección virtual independiente de observador principal, búsqueda meteorológica y astronómica explícitas, enlace de Cielo virtual con zona horaria y sensores deshabilitados. Mantener lugares guardados, edición por reguardado, eliminación, comparación de hasta tres y promoción explícita con IANA confirmada. No recalcular por rebuild, usar caché por lugar y conservar procedencia y privacidad.
- Renderizar resultados de zonas potenciales como celdas de menor radiancia, distancia de círculo máximo aproximada y aviso de verificación independiente. No sugerir acceso vial, terreno, estacionamiento o seguridad. Conservar estados de error/offline, restauración y modo rojo.
- No incorporar Black Marble, World Atlas, calles, terreno, transparencia, SQM, Bortle, parques, rutas ni meteorología nueva como parte de este rediseño. AstroScore permanece DEMO sin evaluación compuesta.

### 6.4 NASA / Observación en contexto — referencia HTML y captura

**Propósito:** consultar contenido astronómico y datos de misiones, sin confundir información del espacio con condiciones locales de observación.

- Composición editorial: fotografía astronómica a ancho completo arriba, relación de aspecto estable y recorte no destructivo cuando sea posible. Debajo, fuente/fecha y título serif, descripción breve y enlace/atribución de créditos.
- El ejemplo muestra APOD (Acantilados Cósmicos de Carina); no usar ese texto ni una imagen inventada como contenido del día. Mostrar fecha real de publicación, crédito y tipo de medio. Si la imagen no se carga, mantener un estado sobrio; si es vídeo, representarlo según el medio real.
- Banda «ISS» con cuadrícula de telemetría alineada (latitud, longitud, altura, velocidad, instante de referencia, proveedor y estado si disponibles). Distinguir datos medidos, calculados o estimados.
- Lista de objetos cercanos a la Tierra (NEO) con identificador, condición, distancia y unidades bien rotuladas, fecha de aproximación y fuente. No afirmar «peligroso» o «próximo» a partir de un número sin una definición respaldada.
- Diseño de la pantalla inspirado en publicaciones espaciales, no imita un producto oficial ni debe sugerir que Astravela está afiliada a NASA.
- APOD, ISS y NEO visibles en el diseño constituyen objetivo de producto, no prueba de una integración existente. Si aún no existen adaptadores aprobados, mostrar contenidos no disponibles y explicación. No introducir endpoints, claves, scraping, cuentas o consumo de pago durante una fase puramente visual.


**Detalle geométrico extraído del HTML de NASA**

| Región | Referencia de composición |
|---|---|
| Fotografía APOD | Ancho completo, altura de referencia 192 (h-48), fondo base y radio 0, `object-cover`; ofrecer acceso a imagen completa y preservar contenido/créditos; adaptar tamaño según pantalla/medio |
| Pie editorial | Banda A, padding 16 × 12, reglas superior e inferior; APOD/fecha Inter 12 en latón, instrumento o crédito técnico Mono 12 a la derecha, título serif 28 / 32, entradilla Inter 12 / 18 y separación 4 |
| Cabecera ISS | Base, padding 16 × 8; etiqueta Inter 12 secundaria, estado Mono 12 azul a la derecha si disponible, divisor inferior |
| Retícula ISS | Dos columnas y dos filas en banda B; padding 16 × 12 por celda y divisores de 1; etiquetas Inter 12, valores Mono 20 / 24, margen 4; latitud/longitud marfil arriba, altitud latón y velocidad marfil abajo |
| Cabecera NEO | Base, padding 16 × 8; etiqueta Inter 12 y unidad/distancia lunar en Mono 12, explicar LD |
| Lista NEO | Filas de ancho completo, 16 × 12, separación de 1; identificador Mono 13 y estado Inter 12 separados por 8; metadatos Mono 12 debajo (Ø, velocidad); distancia Mono 13 derecha y magnitud Mono 12 debajo; primera fila banda A, resto base según estado/selección |

**Límites de aplicación:** la imagen del HTML se sirve desde una URL temporal del prototipo y su texto alternativo describe una imagen «al estilo» de JWST; no descargarla ni atribuirla a NASA/JWST como una observación auténtica. Usar imagen astronómica solo si cuenta con origen, crédito y derechos verificables; si se usa una ilustración genérica de presentación, rotularla como tal y no presentarla como APOD. No mostrar números, fecha APOD, identificación de objeto NEO, distancia, magnitud o estado orbital del HTML como datos reales. «Órbita ascendente» requiere inferencia respaldada, no asumir que ISS está ascendiendo.

La entrega de fase 8 no incluye adaptadores APOD, ISS ni NEO. Construir la pantalla NASA con la misma gramática de fotografía/caption, retícula ISS y lista NEO, usando estados honestos «Integración pendiente» o «Sin datos» y sin solicitar APIs, permisos ni claves. En tests/golden locales se pueden usar fixtures rotulados explícitamente, aislados del repositorio de producción. En uso normal no deben mostrarse telemetrías, riesgos o fechas simuladas. Si no hay fotografía legítima disponible, usar una banda editorial sobria con texto de disponibilidad, no una gran caja vacía. La integración científica y términos de los proveedores quedan para una fase posterior expresamente autorizada.

### 6.5 Agenda / Calendario celeste — referencia HTML y captura

**Propósito:** planificar fenómenos y administrar recordatorios.

- Encabezado técnico «EFEMÉRIDES Y TRÁNSITOS», título serif «Calendario Celeste», zona horaria empleada, sin fijar manualmente «UTC-6».
- Franja de meses navegable con mes activo subrayado en latón. Permitir desplazamiento horizontal y navegación accesible.
- Cronología agrupada por período con total real de eventos. Fecha y hora Mono a la izquierda; título serif y contexto del fenómeno a la derecha; indicador discreto de estado/recordatorio si tiene significado.
- Al pulsar un evento se accede a detalle: definición, hora local y zona IANA, visibilidad/limitación según localidad, datos y fuentes, ventana/rumbo si existen, acciones de brújula y recordatorio cuando sean válidas.
- Mantener las notificaciones locales existentes, edición, cancelación, preferencias y deduplicación; no prometer notificación de eventos todavía no soportados. Una lluvia de meteoros de calendario de referencia no equivale a visibilidad local calculada.
- Los fenómenos de la maqueta (p. ej. ocultaciones, conjunciones o pasos de ISS) son referencias visuales; no poblar la agenda con esos valores hasta disponer de cálculos/proveedores validados.


**Detalle geométrico y de comportamiento extraído del HTML de Agenda**

| Región | Referencia de composición |
|---|---|
| Cabecera | Base, padding 16 × 12; etiqueta Inter 12, título serif 28 / 32, zona Mono 12 a la derecha |
| Meses | Banda A, cuatro celdas iguales visibles en el ejemplo, 12 vertical / 8 horizontal; Mono 12 en mayúsculas; selección latón con subrayado de 2 y separadores de 1 |
| Cabecera cronológica | Banda B, padding 16 × 8, nombre del mes y total real |
| Fila de evento | Retícula de referencia 76 / flexible / 56 unidades lógicas; tres columnas separadas con líneas de 1, fondo base o banda A cuando corresponda |
| Fecha / hora | Columna izquierda, padding 12 × 12; fecha Mono 13, hora Mono 12 secundaria, separación vertical 4 |
| Evento | Columna central, padding 12 × 12; nombre serif 22 / 26, contexto Inter 12 / 18 con margen vertical 4 |
| Recordatorio | Columna derecha con control centrado y área táctil ampliada; estado accesible y sin desbordamiento |

El control de recordatorio distintivo del HTML no es un switch ovalado: muestra una **línea horizontal de 24 × 1 y un cuadrado de 7–8 unidades** al extremo derecho cuando está activo (línea y cuadrado relleno latón), o al extremo izquierdo cuando está desactivado (línea secundaria, cuadrado vacío con contorno). Su área visual es pequeña pero el hit target será de al menos 48 × 48; ofrecer etiqueta/estado accesible y distinguir permiso denegado, borrador, programado, desactivado, no disponible y error. La conmutación visual se confirma solo tras reconciliar el estado real de recordatorios. No copiar el JavaScript que cambia puramente el estado visual sin programar nada. En eventos admitidos permitir modificar/cancelar; en no admitidos explicar el motivo. La fila del evento y el control de recordatorio tienen acciones separadas.

Las pestañas del prototipo alternan paneles de meses sin recargar la página. Trasladar esa interacción a Flutter como selector que trabaja con meses reales, permite explorar períodos adicionales y refleja el conteo local. No fijar diciembre de 2026–marzo de 2027 ni las efemérides de ejemplo; contemplar meses sin eventos, fechas filtradas y ausencia de información.

---

## 7. Navegación: referencia y continuidad funcional

La nueva maqueta muestra exactamente cinco destinos principales: **Inicio · Mapa · Bortle · NASA · Agenda**. Para fase 9 se propone la misma estructura e iconografía con etiqueta **Luz** en lugar de Bortle mientras no haya una clase Bortle respaldada: **Inicio · Mapa · Luz · NASA · Agenda**. Mantener las rutas/identificadores existentes cuando sea posible; es una decisión de adaptación semántica propuesta, no un cambio de arquitectura del motor. La autorización para ejecutar esta navegación llegará cuando el propietario envíe el prompt de fase 9.

| Destino de la maqueta | Funcionalidad asociada |
|---|---|
| Inicio | Observatorio, localidad, condiciones y planificación |
| Mapa | Planetario Cielo y acceso contextual a brújula |
| Bortle → Luz | Cartografía de radiancia nocturna y sitios guardados; no Bortle/SQM |
| NASA | Contenido astronómico y telemetría, sujeto a disponibilidad real |
| Agenda | Eventos, calendario, favoritos y recordatorios |

No eliminar funciones o rutas preexistentes para encajar el diseño. Si perfil/ajustes y alertas dejan de ser pestañas, ubicar accesos visibles, consistentes y accesibles en estación/encabezado o agenda según convenga; pronóstico y brújula mantienen rutas dedicadas. Conservar deep links, navegación Atrás, estado de tab, favoritos, red mode, movimiento reducido, estado de permisos, caché y flujo de alertas.

En fase 9 se propone: acceso discreto a ajustes/perfil y alertas desde el encabezado de Inicio; pronóstico desde la banda de condiciones; brújula desde Mapa/inspector y un acceso manual visible; centro de alertas desde Agenda. Mantener rutas anteriores y enlaces profundos válidos (si se renombran, usar compatibilidad/redirecciones). La pestaña NASA corresponde al diseño elegido y debe explicar su disponibilidad real hasta la integración; no eliminar funciones existentes ni sustituirlas por placeholders. Registrar el cambio de navegación y decisiones en documentación.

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

El diseño no reemplaza la validación del producto. El estado real del repositorio al iniciar la fase 9 determina qué información puede mostrarse. La fase 8 confirma específicamente que radiancia VIIRS no es Bortle/SQM y que AstroScore sigue DEMO; no deshacer estas decisiones científicas para hacer coincidir literalmente la maqueta.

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

- [ ] Las cinco vistas de referencia presentan una familia visual común. Inicio, Mapa, Luz (referencia Bortle), NASA y Agenda reproducen estructura y jerarquía de sus HTML, adaptadas a las capacidades reales. Los datos son reales/explicados.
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

1. Recibido: cinco HTML únicos y cuatro capturas individuales, además del collage previo. No falta ningún HTML. El único material visual opcional adicional sería una captura individual de Inicio a resolución completa o exportaciones de mayor resolución y referencias de pantallas secundarias.
2. Referencias o diseños de estado expandido, detalle de evento/objeto, brújula, notificaciones, preferencias, pronóstico, localidad, errores/empty/offline y modo rojo. Si no existen, derivarlas de este sistema sin regresar al diseño viejo.
3. La fase 9 propone la navegación de cinco destinos de la maqueta, con Luz en lugar de Bortle y accesos secundarios visibles. El nombre de la pestaña puede cambiarse por decisión explícita sin alterar la semántica científica.
4. NASA/ISS/NEO quedan como vista preparada y estados honestos, sin nuevas integraciones en la fase 9.
5. No incorporar el fondo celestial en bucle como recurso global (no forma parte de la estética instrumental final elegida); cualquier uso futuro sería opcional y expresamente aprobado. La marca sigue siendo Astravela salvo decisión explícita.

**Instrucción de vigencia:** al colocar el documento en el proyecto, reemplazar la identidad visual anterior utilizando el nombre/ruta que el repositorio ya identifica como fuente de verdad (por ejemplo, `IDENTIDAD_VISUAL.md`). Si se archiva V1, marcarla como obsoleta y no usarla como fuente conjunta. Mantener el presente documento junto a las referencias aprobadas y no iniciar la fase 9 hasta que el propietario lo indique.
