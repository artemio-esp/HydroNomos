# HydroNomos

App iOS de gestión hídrica para hogares que dependen de una cisterna o tinaco, pensada para la escasez de agua en el norte de México. Lleva el nivel de la reserva, registra el consumo de cada actividad y, cuando se anuncia un corte, calcula cuánta agua usar por día. Funciona **sin conexión a internet**.

> 🥉 Medalla de Bronce en Infomatrix México 2026 (sede estatal Puebla, categoría Desarrollo de Software) · Proyecto presentado al Swift Student Challenge 2026 de Apple.

## Funciones

- **Configuración inicial:** capacidad de la cisterna (en galones) y días de contingencia.
- **Mi tanque:** nivel actual en porcentaje y galones. Muestra un aviso de nivel bajo por debajo del 50 % y uno de nivel crítico por debajo del 30 %, y tiene un botón para marcar el tanque como lleno cuando llega el agua.
- **Registro de consumo:** botones de actividades comunes, cada una con su consumo estimado, más actividades personalizadas. Cada registro se descuenta del nivel del tanque.
- **Historial:** consumo total, promedio por registro y lista de actividades.
- **Modo contingencia:** el usuario indica cuántos días durará el corte y la app calcula el presupuesto diario recomendado. También sugiere medidas de ahorro a partir de la actividad que más registra.
- **Tutorial guiado:** cada pestaña resalta sus elementos la primera vez que se abre.

### Consumos estimados por actividad

| Actividad | Galones |
|---|---|
| Regadera | 30.4 |
| Lavadora | 39.6 |
| Limpieza de la casa | 6.6 |
| Trastes a mano | 6.1 |
| Excusado | 2.4 |
| Higiene (lavabo) | 0.8 |

## Requisitos

- Xcode 16 o posterior
- iOS 16 o posterior (iPhone y iPad)

## Cómo ejecutarlo

```bash
git clone https://github.com/artemio-esp/HydroNomos.git
```

Abre `Package.swift` con Xcode y ejecuta la app en un simulador o en un dispositivo.

## Estructura

```
HydroNomos/
├── MyApp.swift              # Punto de entrada: bienvenida o pestañas principales
├── ContentView.swift        # TabView: Registrar · Mi tanque · Historial
├── welcomeView.swift        # Pantallas de bienvenida
├── setupView.swift          # Configuración de la cisterna
├── tankView.swift           # Nivel del tanque y alertas
├── calculatorView.swift     # Registro de actividades (modelo WaterActivity)
├── logView.swift            # Historial y estadísticas (modelo ActivityLog)
├── contingencyView.swift    # Modo contingencia y plan de ahorro
├── Tutorial/                # Tutorial guiado con overlays por pestaña
└── Assets.xcassets/
```

## Tecnologías

- Swift y SwiftUI
- Persistencia local con `@AppStorage` (UserDefaults). El historial y las actividades personalizadas se guardan como JSON con `Codable`.
- Sin dependencias externas ni conexión a internet.

## Autor

**Artemio Espino Argüelles** · Ingeniería Mecánica, UDLAP · [@artemio-esp](https://github.com/artemio-esp)
