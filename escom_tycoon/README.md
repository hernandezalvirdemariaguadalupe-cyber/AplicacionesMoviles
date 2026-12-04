<div align="center">

# INSTITUTO POLITÉCNICO NACIONAL
### ESCUELA SUPERIOR DE CÓMPUTO

<br/>

## **Desarrollo de Aplicaciones Móviles Nativas**
### **Proyecto: Cafetería ESCOM Tycoon**

---

**Profesor:** M. en C. Gabriel Hurtado Avilés  
**Grupo:** 7CV4 &nbsp;|&nbsp; **Ciclo Escolar:** 2027-1  

---

### **Integrantes del Equipo**

| Integrante | Nombre Completo | Boleta | Parte |
| :---: | :--- | :---: | :--- |
| 1 | **Hernández Alvirde María Guadalupe** | 2022630105 | Base del proyecto, P1, estado CARGA |
| 2 | _(pendiente)_ | | P2 Mi puesto, LISTA VACÍA, menú de pausa y ERROR |
| 3 | _(pendiente)_ | | P3 Comprar insumos, DATO INVÁLIDO, P4 Precios |
| 4 | Brandon Velazquez Beltran | 2023630925 | P5 Día en curso, P6 Resumen del día |

</div>

---

## 1. El juego

Administras el puesto de la cafetería de ESCOM. Cada día:

1. **Compras insumos** (tortas, café, burritos y agua) con tu saldo.
2. **Pones precios** entre el costo y 3 veces el costo. Más caro = menos clientes.
3. **Abres el puesto** de 7:00 a 15:00; el receso de las 11:00 es la hora pico.
4. Al cerrar ves el **resumen**: lo que sobra de torta, café y burrito se pierde; el agua se guarda.
   Si muchos clientes se van sin comprar baja tu reputación (★), y con menos reputación llegan menos clientes.

Saldo inicial: **$2,000**. Reputación inicial: **★★☆**.

## 2. Tecnología

- Flutter 3.50 / Dart 3.14, Android e iOS, orientación horizontal.
- `shared_preferences` para guardar la partida.
- Sin paquetes de estado: `ChangeNotifier` + `InheritedNotifier` (`JuegoScope`).

```powershell
cd escom_tycoon
```
```powershell
flutter pub get
```
```powershell
flutter run
```
```powershell
flutter analyze; flutter test
```

## 3. Estructura

```
lib/
├── main.dart, app.dart        # arranque y rutas
├── tema.dart                  # colores de las maquetas (Colores.guinda, ...)
├── modelo/                    # Producto, Partida, ResumenDia
├── logica/
│   ├── reglas.dart            # reglas puras: compra, precios, reputación, formato
│   └── simulador_dia.dart     # simulación minuto a minuto de un día
├── datos/repositorio_partida.dart  # guardar / cargar (real y en memoria)
├── estado/                    # JuegoController + JuegoScope
├── widgets/
│   ├── comunes.dart           # BarraEstado, Estrellas, BotonJuego, PanelJuego,
│   │                          # EtiquetaEstado, SelectorCantidad
│   ├── escenario.dart         # FondoEscom, PuestoCafeteria
│   ├── dialogo_error_guardado.dart
│   └── pantalla_pendiente.dart  # marcador temporal (se borra al final)
└── pantallas/                 # una por pantalla (p1_ ... p6_, carga)
```

Desde cualquier pantalla:

```dart
final juego = JuegoScope.of(context);   // se redibuja cuando cambia la partida
final partida = juego.actual;           // saldo, dia, reputacion, inventario, precios
juego.comprar(carrito);                 // P3 → ResultadoCompra
juego.fijarPrecios(precios);            // P4 → productos inválidos
final dia = juego.iniciarDia();         // P5 → SimuladorDia
await juego.terminarDia(dia);           // P5 → ResumenDia (lo lee P6)
await juego.guardar();                  // P2 → false = estado ERROR
```

Dentro de `onPressed` usa `JuegoScope.leer(context)` (no redibuja).

## 4. Reparto de pantallas

Cada pantalla pendiente ya tiene su archivo con un comentario `TODO` que dice exactamente qué debe
llevar según la maqueta. Mientras no está hecha muestra un marcador con botones para seguir el
flujo, así que la app siempre se puede correr de principio a fin.

| Pantalla | Archivo | Responsable | Estado |
| :--- | :--- | :---: | :---: |
| P1. Inicio y selección de partida | `pantallas/p1_inicio.dart` | Integrante 1 | ✅ |
| Estado CARGA | `pantallas/carga.dart` | Integrante 1 | ✅ |
| P2. Mi puesto + LISTA VACÍA + Pausa / ERROR | `pantallas/p2_mi_puesto.dart` | Integrante 2 | ⏳ |
| P3. Comprar insumos + DATO INVÁLIDO | `pantallas/p3_comprar_insumos.dart` | Integrante 3 | ⏳ |
| P4. Precios | `pantallas/p4_precios.dart` | Integrante 3 | ⏳ |
| P5. Día en curso | `pantallas/p5_dia_en_curso.dart` | Integrante 4 | ✅ |
| P6. Resumen del día | `pantallas/p6_resumen_dia.dart` | Integrante 4 | ✅ |

Maquetas: [pantallas](docs/maquetas/pantallas.webp) y [estados](docs/maquetas/estados.png).

## 5. Cómo subir tu PR

1. Pide acceso de colaborador a la dueña del repositorio (o haz *fork*).
2. Clona y crea tu rama desde `main`:
   ```powershell
   git clone https://github.com/hernandezalvirdemariaguadalupe-cyber/AplicacionesMoviles.git
   ```
   ```powershell
   cd AplicacionesMoviles; git switch -c escom-tycoon/p2-mi-puesto
   ```
   Nombres de rama: `escom-tycoon/p2-mi-puesto`, `escom-tycoon/p3-p4-insumos-precios`,
   `escom-tycoon/p5-p6-dia-resumen`.
3. **Toca solo tus archivos** de `lib/pantallas/`. Si necesitas cambiar algo compartido
   (`widgets/`, `logica/`, `estado/`), avísalo en el PR para no chocar con las demás.
4. Antes de subir:
   ```powershell
   cd escom_tycoon; dart format lib test; flutter analyze; flutter test
   ```
   Las tres cosas deben pasar sin errores. Agrega al menos una prueba de tu pantalla en `test/`
   (usa `RepositorioEnMemoria` como en `test/p1_inicio_test.dart`).
5. Sube tu rama y abre el PR hacia `main`:
   ```powershell
   git push -u origin escom-tycoon/p2-mi-puesto
   ```
   En la descripción del PR incluye: qué pantalla(s), captura(s) en Android y cómo probarlo.
   Pon tu nombre y boleta en la tabla de integrantes de este README.
6. Otra integrante revisa y aprueba antes de hacer *merge*.

## 6. Capturas de pantalla

_(Se agregan cuando estén todas las pantallas.)_
