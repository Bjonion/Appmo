# Estructura de InmoConecta

## Reorganización inicial (referencia histórica)

Primera etapa de la entrega final, 5 de diciembre de 2026. Se utiliza la
organización de `mvvm_flutter.zip` como referencia, conservando la interfaz de
InmoConecta. No se copian sus servicios Firebase, credenciales, datos de negocio
ni interfaz. Proyecto Firebase previsto: `inmoconecta-714c1`, aún sin conectar.

## Estado actual de la integración

Authentication y perfiles están conectados a Firebase. `main.dart` inyecta
`FirestorePropiedadesService` en el catálogo de la sesión real. Los contratos
de propiedades son asíncronos; el ViewModel mantiene estado de carga, error y
resultados. El formulario espera la escritura antes de volver al catálogo.
`PropiedadesMemoriaService` queda disponible para las pruebas del prototipo.
Las oportunidades reales utilizan `FirestoreOportunidadesService` y un contrato
asíncrono; su fuente en memoria queda para pruebas. Las preferencias del catálogo usan un servicio local de SharedPreferences,
separado por UID e inyectado en su ViewModel. SQLite sigue pendiente.

El bloque de acceso de Andrés terminó en `bb5be39`. La persistencia de
propiedades de Julián se registró en `b898719`. Las oportunidades se preparan
en `codex/julian-oportunidades-firestore`, basada en ese commit. La persistencia de
propiedades se prepara en `codex/julian-propiedades-firestore`, basada en ese
commit y pendiente de revisión; esta rama aún contiene los commits anteriores
no integrados en main. Los PR deberán respetar ese orden de dependencia.

Las secciones siguientes describen la migración inicial y sus pruebas; para el
estado remoto vigente consultar `docs/firebase.md`.

## Responsabilidades

| Carpeta | Responsabilidad |
|---|---|
| `lib/domain/models/` | Propiedad y Oportunidad, sin dependencias de Flutter o Firebase. |
| `lib/domain/reglas/` | Reglas de distribución de la comisión. |
| `lib/data/service/` | Contratos de acceso a propiedades y oportunidades. |
| `lib/data/service/local/` | Implementaciones temporales en memoria y datos de ejemplo. No es SQLite. |
| `lib/data/repository/` | Acceso a los servicios sin exponerlos a las vistas. |
| `lib/ui/<funcionalidad>/view_model/` | Validaciones, construcción de registros, filtros y actualización de listas. |
| `lib/ui/<funcionalidad>/widgets/` | Las seis pantallas con sus controles y widgets privados originales. |
| `lib/ui/core/` | Formato de moneda compartido por oportunidades y registro. |
| `lib/config/` | Composición de dependencias de demostración. |

Las carpetas de servicios remotos, el modelo Usuario y la configuración de
Firebase se incorporarán al implementar esas funcionalidades, sin archivos
vacíos ni configuraciones inventadas.

## Recorrido de los datos

El catálogo llama a su ViewModel, que utiliza PropiedadesRepository, que delega
en PropiedadesService. En esta etapa, la implementación es
PropiedadesMemoriaService. Las pruebas también inyectan otra implementación
para comprobar que el ViewModel no depende de los datos de ejemplo.

Oportunidades utiliza el mismo patrón. Los ViewModels de estas listas extienden
ChangeNotifier; las vistas se suscriben y liberan sus listeners en dispose.

Acceso y formularios delegan validaciones y conversiones en clases ViewModel
sencillas. Los controladores de texto, FormState, visibilidad del resumen,
selección visual de imagen y Navigator siguen en los widgets porque pertenecen
a la interacción visual. No requieren todos un ChangeNotifier. El detalle sigue
siendo StatelessWidget y no necesita un ViewModel vacío: solo presenta el objeto
que recibe.

## Comportamiento conservado

- Las mismas seis pantallas, colores, textos, espaciados y widgets auxiliares.
- Correo y contraseña demostrativos, selector de rol y navegación push/pop.
- Filtros que se aplican al pulsar Filtrar.
- Formularios que devuelven su resultado a la pantalla anterior.
- Lista nueva de propiedades al abrir otro catálogo, y oportunidades iniciales
  al volver a abrir esa ruta. No se introduce persistencia de forma implícita.
- Selección de imagen simulada y marcadores gráficos originales.
- Las reglas y el redondeo monetario originales. El 3 % de la presentación
  continúa siendo un ejemplo, no una restricción del código.

Los contratos actuales son síncronos porque conservan el funcionamiento en
memoria. La integración Firebase/SQLite añadirá operaciones asíncronas y los
estados de carga, vacío, error y desconexión. Esta etapa no sustituye ese trabajo.

## Verificación

`test/pantallas_diseno_test.dart` compara las seis vistas con imágenes capturadas
antes de mover el código. La comparación usa la misma fuente de pruebas de
Flutter y un lienzo de 800 × 1100; no reemplaza pruebas en teléfonos reales.
Una captura inicial a 440 píxeles produjo desbordamientos con la fuente de
pruebas en P-02, P-04 y P-06, antes de la migración. No se alteró el diseño para
corregirlos en esta reorganización; se debe revisar el comportamiento móvil con
fuentes reales en la etapa de validación de dispositivos.

`test/logica_demo_test.dart` verifica validaciones, filtros, registros, reparto,
ciclo de vida y cambio de fuente de datos. `test/navegacion_test.dart` recorre
los tres roles, el detalle, la cancelación del formulario y la oportunidad.

Comandos: `flutter analyze` y `flutter test`. No regenerar los goldens para
ocultar diferencias: primero revisar si un cambio visual era intencional.
