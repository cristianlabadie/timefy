# Hora y Clima · widget para StandBy (iOS 17+)

Widget de WidgetKit que muestra la hora + el clima actual con íconos según la condición,
con 5 diseños que se eligen desde **Editar widget** (AppIntents):

| Diseño | Qué muestra | Ideal para |
|---|---|---|
| Clásico | fecha, hora grande, ícono + temperatura + máx/mín | una mitad con todo |
| Dividido | horas y minutos apilados ‖ ícono, temperatura y estado | una mitad con todo, más legible de lejos |
| Pronóstico | hora + clima actual + próximas 4 horas | una mitad con planificación |
| Minimal | hora gigante y una línea de clima | reemplazar el reloj de Apple |
| Solo clima | ciudad, temperatura gigante, estado, máx/mín, % lluvia | la otra mitad, junto al reloj de Apple |

Opciones extra: color (automático según el clima, blanco, naranja, cian, verde, rosa), 24 h / 12 h y °C / °F.
Todos los diseños muestran la fecha. **Segundos en vivo** (opción "Segundos"): dígitos que corren cada segundo
junto a la hora, una barra que se llena cada minuto, ambos o ninguno. Se animan solos, sin gastar recargas del widget.
También funciona en tamaño mediano en la pantalla de inicio.

El clima viene de **Open-Meteo** (gratis, sin API key ni cuenta de pago). El widget se recarga cada hora
(una entrada por minuto para el reloj), y si falla la red usa el último clima guardado.

## Abrir en Xcode

```bash
brew install xcodegen          # una vez
cd StandByClima
xcodegen generate
open StandByClima.xcodeproj
```

Antes de compilar:
1. En `project.yml` pon tu `DEVELOPMENT_TEAM` (o elígelo en Signing & Capabilities de ambos targets).
2. Si `com.crispy` no está disponible, cambia el prefijo de bundle id y el App Group
   (`group.com.crispy.StandByClima`) en `project.yml` **y** en `Shared/SharedStore.swift`.
3. Corre el esquema **StandByClima** en tu iPhone, abre la app y toca **Usar mi ubicación** (o busca una ciudad).

## Estructura

```
App/       app de configuración (ubicación, ciudad manual, clima actual, instrucciones)
Shared/    modelo, cliente Open-Meteo, códigos WMO → SF Symbols, opciones (AppEnum), App Group
Widget/    timeline provider, intent de configuración y los 5 diseños
```

## Notas de StandBy
- StandBy usa widgets **pequeños**: cada mitad de la pantalla es un widget (o una pila).
- En StandBy el fondo del widget se oculta (negro puro); en modo nocturno iOS tiñe todo de rojo, los íconos incluidos.
- Si el clima no aparece, abre la app una vez: el widget necesita que la app haya pedido permiso de ubicación.
