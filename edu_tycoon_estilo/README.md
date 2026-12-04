<div align="center">

# INSTITUTO POLITÉCNICO NACIONAL
### ESCUELA SUPERIOR DE CÓMPUTO

## **Desarrollo de Aplicaciones Móviles Nativas**
### **EDU Tycoon: ambientación del campus, obras y ciclo de día y noche**

**Profesor:** M. en C. Gabriel Hurtado Avilés  
**Grupo:** 7CV4 &nbsp;|&nbsp; **Ciclo Escolar:** 2027-1

**Ciudad de México, diciembre de 2026**

</div>

---

## 1. Introducción

[EDU Tycoon](https://github.com/gabrielhuav/EDU_Tycoon) es un juego de gestión
hecho con libGDX y Kotlin en el que administras un campus del Politécnico.
Mi contribución le da al campus el aspecto de un juego *tycoon* móvil, sin tocar
la economía del juego: vegetación y andadores, lotes en venta, edificios que se
construyen con andamios, luz según la hora del día y un nuevo cuadro de diálogo
para el Ing. Cárdenas.

El cambio se propone en el PR
[gabrielhuav/EDU_Tycoon#12](https://github.com/gabrielhuav/EDU_Tycoon/pull/12).

### Coordinación con otros PRs

Antes de proponerlo revisé los PRs abiertos del proyecto para no repetir trabajo:

| PR | Qué hace | Relación con este PR |
| :--- | :--- | :--- |
| #7 | Integración del equipo: HUD y ventanas nuevos, peatones, autos, interiores | El HUD y las ventanas ya los rediseña el #7, así que este PR **no los toca** |
| #10 | Dificultad e inteligencia del rival | Sin relación; se fusiona sin conflictos |
| #11 | Decoraciones del IPN que se compran y bienestar estudiantil | Los árboles evitan sus lotes de decoración y los nombres no se confunden |

Este PR solo agrega lo que ningún otro tiene.

## 2. Qué cambió

| Área | Antes | Ahora |
| :--- | :--- | :--- |
| **Campus** | Césped liso y calles de una celda | Andadores anchos, árboles, pinos, cerezos, flores, arbustos, faroles y bancas |
| **Lotes en venta** | Solo un texto flotante | Lote de tierra con banqueta, letrero y etiqueta en píldora |
| **Comprar o mejorar** | El edificio aparece de golpe | Andamios, el edificio crece de abajo hacia arriba y una barra muestra los segundos restantes |
| **Hora del día** | No existía | Amanecer, día, atardecer y noche (un día cada 4 ciclos escolares); de noche se encienden los faroles |
| **Diálogo** | Caja blanca con borde guinda | Caja azul con placa verde para el nombre, letra Fredoka One y aviso "Toca para continuar" |
| **Fuera del mapa** | Vacío negro | Césped (con la luz de la hora) |

## 3. Capturas: antes y después

Todas las capturas se tomaron en el mismo emulador (Android, 2400×1080) y con
el mismo recorrido en cada versión: partida nueva, tutorial, compra de un
edificio y vista del campus. Para poder comprar, ambas versiones de captura
empezaron con $50M; ese cambio no forma parte del PR.

### Diálogo del Ing. Cárdenas

| Antes | Después |
| :---: | :---: |
| ![Diálogo antes](capturas/antes_1_dialogo.jpg) | ![Diálogo después](capturas/despues_1_dialogo.jpg) |

### Tutorial sobre el campus

| Antes | Después |
| :---: | :---: |
| ![Tutorial antes](capturas/antes_2_tutorial.jpg) | ![Tutorial después](capturas/despues_2_tutorial.jpg) |

### Vista inicial del mapa

| Antes | Después |
| :---: | :---: |
| ![Vista inicial antes](capturas/antes_3_vista_inicial.jpg) | ![Vista inicial después](capturas/despues_3_vista_inicial.jpg) |

### Al comprar un edificio

| Antes | Después |
| :---: | :---: |
| ![Compra antes](capturas/antes_4_compra.jpg) | ![Compra después](capturas/despues_4_compra.jpg) |

### Edificio terminado

| Antes | Después |
| :---: | :---: |
| ![Edificio antes](capturas/antes_5_compra_fin.jpg) | ![Edificio después](capturas/despues_5_compra_fin.jpg) |

### Campus al atardecer

| Antes | Después |
| :---: | :---: |
| ![Campus antes](capturas/antes_6_campus.jpg) | ![Campus después](capturas/despues_6_campus.jpg) |

## 4. Implementación

Casi todo el código está en archivos nuevos, para no chocar con otros PRs:

- **`AmbientacionCampus.kt`**: coloca árboles, flores, faroles, bancas y
  andadores de forma determinista (el mismo campus en cada partida), lejos de
  las calles y fuera de cualquier lote del mapa. Las piezas se guardan por
  zonas para revisar solo las cercanas a la cámara.
- **`ConstruccionAnimada.kt`**: lleva el tiempo de cada obra; avanza con la
  velocidad del juego (se detiene en pausa y va al doble en 2x).
- **`CicloDiaNoche.kt`**: calcula la luz a partir de los ciclos jugados, así
  que no hay que guardar nada nuevo en la partida.
- **`DialogoActor.kt`**: nuevo aspecto del cuadro de diálogo; la lógica de
  avanzar, retroceder y capturar el nombre no cambia.
- **`EstiloUI.kt` y `EstiloVisual.kt`**: la fuente Fredoka One (licencia OFL)
  y los paneles redondeados. La fuente solo se usa en estos componentes; el
  resto del juego conserva su letra.
- **`GameScreen.kt`**: dibuja el mapa por capas (andadores, lotes, árboles y
  edificios de atrás hacia adelante, luz de faroles, barras de obra); el HUD
  es el original.
- Los árboles, el andamio y los íconos son PNG dibujados por código, sin arte
  de terceros; se regeneran con `README_for_IAs/tools/generar_estilo_visual.py`.

## 5. Pruebas

- `./gradlew :core:test`: pruebas unitarias del juego, sin fallos, incluidas
  5 nuevas para las obras y el ciclo de día y noche (`EstiloVisualNuevoTest`).
- `./gradlew :android:assembleDebug`: el APK compila.
- Prueba manual en el emulador: partida nueva y tutorial, compra de un
  edificio con su obra, paso del día a la noche con los faroles y carga de
  una partida guardada.
- Fusión de prueba contra los PRs #7, #10 y #11: este PR no agrega conflictos
  con el #7, ninguno con el #10 y uno solo con el #11 (en el dibujo del mapa).
