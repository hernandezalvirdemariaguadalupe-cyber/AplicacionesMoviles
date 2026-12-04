<div align="center">

# INSTITUTO POLITÉCNICO NACIONAL
### ESCUELA SUPERIOR DE CÓMPUTO

## **Desarrollo de Aplicaciones Móviles Nativas**
### **EDU Tycoon: rediseño visual al estilo *tycoon***

**Profesor:** M. en C. Gabriel Hurtado Avilés  
**Grupo:** 7CV4 &nbsp;|&nbsp; **Ciclo Escolar:** 2027-1

**Ciudad de México, diciembre de 2026**

</div>

---

## 1. Introducción

[EDU Tycoon](https://github.com/gabrielhuav/EDU_Tycoon) es un juego de gestión
hecho con libGDX y Kotlin en el que administras un campus del Politécnico.
Mi contribución le da un estilo visual de *tycoon* móvil, sin tocar la lógica
del juego: un HUD con barras de recursos, un campus con vegetación y andadores,
y ventanas y botones nuevos en verde y naranja, con la letra Fredoka One.

El cambio se propone en el PR
[gabrielhuav/EDU_Tycoon#12](https://github.com/gabrielhuav/EDU_Tycoon/pull/12).

## 2. Qué cambió

| Área | Antes | Ahora |
| :--- | :--- | :--- |
| **HUD** | Texto plano sobre una franja oscura | Píldoras con ícono para dinero, reputación y alumnos; reloj del ciclo con barra; botones de menú, velocidad, centrar y zoom |
| **Campus** | Césped liso, calles de una celda, fondo negro fuera del mapa | Andadores anchos, árboles, arbustos, faroles y bancas; lotes en venta con letrero; césped también fuera del mapa |
| **Ventanas** | Estilo por defecto de VisUI (gris oscuro) | Panel azul noche con encabezado verde y tarjetas con íconos |
| **Botones** | Rectángulos planos | Botones redondeados con relieve: verde (acción principal) y naranja (secundaria o salir) |
| **Letra** | Fuente bitmap de VisUI y fuente pixelada | Fredoka One (licencia OFL) en todo el juego |

## 3. Capturas: antes y ahora

Todas las capturas se tomaron en el mismo emulador (Android, 2400×1080), con la
misma partida guardada y los mismos toques en cada versión.

### Pantalla de inicio

| Antes | Ahora |
| :---: | :---: |
| ![Inicio antes](capturas/antes_1_inicio.jpg) | ![Inicio ahora](capturas/ahora_1_inicio.jpg) |

### Selección de partida

| Antes | Ahora |
| :---: | :---: |
| ![Selección antes](capturas/antes_2_seleccion.jpg) | ![Selección ahora](capturas/ahora_2_seleccion.jpg) |

### Partidas guardadas

| Antes | Ahora |
| :---: | :---: |
| ![Partidas antes](capturas/antes_3_partidas.jpg) | ![Partidas ahora](capturas/ahora_3_partidas.jpg) |

### Ficha de un edificio (Gestión del Plantel)

| Antes | Ahora |
| :---: | :---: |
| ![Ficha antes](capturas/antes_4_ficha.jpg) | ![Ficha ahora](capturas/ahora_4_ficha.jpg) |

### Campus

| Antes | Ahora |
| :---: | :---: |
| ![Campus antes](capturas/antes_5_campus.jpg) | ![Campus ahora](capturas/ahora_5_campus.jpg) |

### Menú de pausa

| Antes | Ahora |
| :---: | :---: |
| ![Menú antes](capturas/antes_6_menu.jpg) | ![Menú ahora](capturas/ahora_6_menu.jpg) |

## 4. Implementación

- **`EstiloUI.kt`**: genera los botones (verde, naranja y gris desactivado) y las
  ventanas como 9-patches con `Pixmap`, y cambia los estilos del skin de VisUI
  al iniciar, así todas las ventanas los heredan. También crea la fuente
  Fredoka One al tamaño real de la pantalla para que se vea nítida.
- **`EstiloVisual.kt`**: paleta y paneles del HUD.
- **`DecoracionCampus.kt`**: coloca árboles, arbustos, faroles, bancas y
  andadores de forma determinista, lejos de las calles y fuera de los terrenos
  de los edificios. Se dibujan de atrás hacia adelante junto con los edificios.
- **`GameScreen.kt`**: HUD nuevo y dibujo del mundo por capas (andadores, lotes,
  árboles y edificios, etiquetas y burbujas de ingresos).
- **`BuildingInfoWindow.kt`**: ficha del plantel con tarjetas e íconos.
- Los íconos y la decoración son PNG dibujados por código, sin arte de
  terceros; se regeneran con `README_for_IAs/tools/generar_estilo_visual.py`.

## 5. Pruebas

- `./gradlew :core:test`: pruebas unitarias del juego, sin fallos.
- `./gradlew :android:assembleDebug`: el APK compila.
- Prueba manual en el emulador: partida nueva y tutorial, compra de un
  edificio, fichas de los lotes, menú de pausa, interruptores de audio y
  rival, velocidad (1x, 2x, pausa), centrar y zoom.
