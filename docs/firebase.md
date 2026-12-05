# Configuración de Firebase

## Estado del paso inicial

- Proyecto `inmoconecta-714c1`, con acceso verificado mediante Firebase CLI.
- Android (`com.example.appflutter`) y Web registrados con FlutterFire CLI 1.5.0.
- `firebase_core` 5.2.0 inicializa Firebase antes de mostrar la aplicación.
- El paso inicial conservó el acceso demostrativo. La conexión posterior de
  Authentication y perfiles se detalla abajo; Storage sigue pendiente.
- iOS, macOS y Windows no están configurados.
- Rama `codex/configuracion-firebase`, basada en `a081d0f`. Ambas etapas requieren revisión mediante PR antes de integrarse.

## Preparación de otro equipo

Con Flutter, Firebase CLI y una cuenta autorizada en el proyecto:

```sh
firebase login --no-localhost
dart pub global activate flutterfire_cli 1.5.0
flutter pub get
dart pub global run flutterfire_cli:flutterfire configure --project=inmoconecta-714c1 --platforms=android,web --android-package-name=com.example.appflutter --out=lib/firebase_options.dart --yes
```

Completar personalmente la autorización de Google cuando la CLI lo solicite. No compartir códigos, tokens ni cuentas de servicio.

Es necesario generar la configuración antes de analizar, probar o compilar un clon nuevo. `lib/firebase_options.dart` y `android/app/google-services.json` se generan localmente y están excluidos de Git. `firebase.json` y `.firebaserc` conservan la vinculación reproducible.

La configuración de cliente contiene identificadores públicos; no sustituye las reglas de seguridad. `.env.example` es una referencia de nombres, no un mecanismo de carga de variables.

## Validación

```sh
firebase apps:list --project inmoconecta-714c1 --non-interactive
flutter analyze
flutter test
flutter build web
```

Las pruebas de widgets comprueban el prototipo sin acceder a Firebase. Compilar Web verifica la integración, pero no demuestra autenticación ni persistencia. La comprobación en dispositivo Android queda pendiente.

Resultado del 5 de diciembre de 2026: análisis sin incidencias, 17 pruebas
aprobadas y compilación Web completada. Se declaró `flutter_web_plugins` del
SDK para el registro de plugins Web. La compilación muestra un aviso no
bloqueante sobre la fuente CupertinoIcons. La validación manual posterior en
navegador se registra al final; Android sigue pendiente.

## Acceso y perfil: conexión local

La base de Authentication quedó en `8a709d9`, con autoría de Andrés. El siguiente
cambio, todavía sin commit, conecta `main` a `SesionViewModel` y `SesionPantalla`.
El formulario llama a Authentication; sus errores conservan lo escrito y el
botón se deshabilita mientras se envía. En el acceso real no se elige un rol.

Después de autenticar (incluida una sesión restaurada por el SDK), se consulta
`usuarios/{uid}` en Firestore, usando el UID de Firebase. El campo `rol` debe ser
exactamente `Comprador`, `Propietario` o `Agente`. La consulta exige servidor en
esta etapa: no concede acceso usando un perfil en caché. Un perfil ausente,
inválido o inaccesible bloquea el catálogo y permite reintentar o cerrar sesión.
Las respuestas de una consulta anterior se descartan si la sesión cambia.

Cerrar sesión llama a Firebase y elimina el navegador privado completo. Las
oportunidades todavía son demostrativas; la conexión de propiedades se detalla abajo.
`MainApp` permite inyectar una pantalla inicial para las pruebas históricas;
el punto de entrada `main` siempre construye la sesión real.

### Configuración remota de Firestore

El 5 de diciembre de 2026 se habilitó la API de Firestore mediante la sesión
existente de Firebase CLI. Con confirmación del equipo se creó `(default)` en
`us-east1` (Carolina del Sur), edición Standard y modo nativo. No se cambió el
plan de facturación. La ubicación no se puede cambiar después de crear la base.
La creación y la ubicación fueron verificadas con `firestore:databases:get`.

`firebase.json` vincula la base con `firestore.rules`. Firebase compiló y
desplegó estas reglas correctamente. Una lectura REST sin credenciales a
`usuarios/verificacion-sin-sesion` devolvió HTTP 403 `PERMISSION_DENIED`,
sin crear datos. Esta comprobación no sustituye las pruebas con usuarios de
distintos roles y UID, cuyos resultados posteriores se registran abajo.

```sh
firebase firestore:databases:get '(default)' --project inmoconecta-714c1 --non-interactive
firebase deploy --only firestore:rules --project inmoconecta-714c1 --non-interactive
```

### Authentication y cuentas de prueba

El 5 de diciembre de 2026 se habilitó correo y contraseña con la CLI oficial:

```sh
firebase deploy --only auth --project inmoconecta-714c1 --non-interactive
```

`firebase.json` declara `auth.providers.emailPassword: true`. Se verificaron
`signIn.email.enabled` y `passwordRequired` en la configuración remota. No se
habilitaron otros proveedores ni se solicitó cambiar el plan de facturación.

Se crearon estas cuentas sintéticas, sin enviar mensajes ni verificar correos:

| Rol | Correo de prueba |
|---|---|
| Comprador | inmoconecta.prueba.comprador@example.com |
| Propietario | inmoconecta.prueba.propietario@example.com |
| Agente | inmoconecta.prueba.agente@example.com |

Cada UID tiene un documento `usuarios/{uid}` con `id`, `nombre`, `correo`,
`rol`, `fechaCreacion` y `esPrueba: true`. Los perfiles se crearon con la sesión
administrativa de Firebase CLI; nunca concediendo escritura de roles al cliente.

Las contraseñas aleatorias y los UID están exclusivamente en el archivo local
`.env.cuentas-prueba.json`, excluido de Git y con permisos de propietario `600`.
La app no carga ese archivo. Consultarlo localmente para ingresar desde la app;
no incluirlo en commits, capturas ni materiales de exposición. Julián necesitará
recibir las credenciales por un canal privado del equipo para probar en su equipo.

### Evidencia remota y límites

El script reproducible utiliza Node.js 22 y las cuentas ya preparadas:

```sh
node scripts/verificar_acceso_remoto.mjs
```

Resultado: los tres roles ingresaron, leyeron su propio perfil y renovaron el
token. Para cada uno se rechazaron con HTTP 403 el perfil ajeno, el listado de
usuarios y la escritura del perfil propio. La escritura probada intenta el
mismo rol existente, sin conceder permisos adicionales. También se rechazaron
una contraseña incorrecta y una lectura anónima. El script no imprime ni guarda
tokens y no crea cuentas; requiere la configuración local de Android y el
archivo privado de cuentas. No ejecutarlo como prueba sin conexión.

Las 25 pruebas locales del paso previo cubren el flujo con servicios simulados,
no con el SDK contra el servidor.

### Validación manual en navegador — 5 de diciembre de 2026

El usuario confirmó haber probado personalmente los tres roles en la app
servida en `http://127.0.0.1:7357`. El asistente no operó el navegador.

| Rol | Ingreso al catálogo | Sesión al recargar | Cierre vuelve al formulario |
|---|---|---|---|
| Comprador | Confirmado | Confirmado | Confirmado |
| Propietario | Confirmado | Confirmado | Confirmado |
| Agente | Confirmado | Confirmado | Confirmado |

La evidencia es el reporte del usuario; no se capturaron imágenes ni se ejecutó
una prueba visual automatizada. Esto confirma el recorrido indicado en Web,
sin extender el resultado a Android, al reinicio completo del navegador ni a
otros recorridos. La prueba en dispositivo Android continúa pendiente.

### Registro desde la aplicación

El formulario permite alternar entre ingresar y crear una cuenta con correo y
contraseña. Las cuentas nuevas reciben únicamente el rol Comprador. Propietario
y Agente se asignan desde un entorno administrativo, no desde el cliente.

Al resolver una sesión, una transacción crea el perfil solo si no existe;
preserva cualquier rol existente. Si Authentication crea la cuenta pero falla
Firestore, la pantalla permite reintentar o salir e ingresar con esa misma
cuenta. No se duplica el usuario ni se sobrescribe un perfil existente.

Las reglas permiten crear únicamente `usuarios/{uid}` propio con los campos
`id`, `correo`, `rol` y `fechaCreacion`; verifican UID, correo del token, rol
Comprador y fecha del servidor. Siguen denegadas las actualizaciones, el borrado,
los listados y el acceso a otras colecciones. No son las reglas finales para
propiedades y oportunidades.

El registro no envía un correo de verificación ni recupera contraseñas todavía.
El usuario confirmó la prueba manual del nuevo formulario en Web: registro,
ingreso como Comprador, cierre de sesión e ingreso posterior correctos. Las
pruebas automatizadas cubren error sin pérdida de campos, envío único y
recuperación del perfil después de un fallo.

Validación del paso: análisis sin incidencias, 27 pruebas aprobadas y compilación
Web correcta. Una cuenta sintética adicional se registró por REST y creó su
perfil Comprador usando las reglas desplegadas. Se denegaron los intentos de
crear roles Agente y Propietario, perfil ajeno y campos extra. Se repitió con
éxito el script de los tres roles existentes. La cuenta adicional queda
identificada en `.env.registro-prueba.json`, privado y excluido de Git; no se
eliminó. Estas comprobaciones no sustituyen la prueba manual del formulario.

## Referencias

- [Configuración oficial de Flutter y Firebase](https://firebase.google.com/docs/flutter/setup).
- [Referencia de Firebase CLI](https://firebase.google.com/docs/cli).
- [Authentication con correo y contraseña](https://firebase.google.com/docs/auth/flutter/password-auth).
- [Ubicaciones de Firestore](https://firebase.google.com/docs/firestore/locations).

Validación manual del registro confirmada por el usuario el 5 de diciembre de
2026. No se operó el navegador desde el asistente.

## Persistencia de propiedades — rama de Julián

Rama `codex/julian-propiedades-firestore`, basada en `bb5be39`. Pendiente de
commit y aprobación del equipo. La sesión real recibe un repositorio con
`FirestorePropiedadesService`; las pruebas históricas usan el servicio en memoria
mediante el mismo contrato asíncrono.

- Catálogo: consulta `propiedades` desde el servidor, con carga, vacío, error,
  reintento y botón de actualización. Los filtros siguen siendo ciudad y tipo.
- Formulario: guarda antes de regresar; ante un fallo mantiene sus campos y
  permite reintentar. Cada apertura genera un ID estable para esos reintentos.
- La transacción no encola una publicación sin conexión. Si ya existe el mismo
  ID con los mismos datos, el reintento no duplica la ficha. No hay caché SQLite.
- Precio almacenado como `precioPesos` entero y presentado con formato de pesos.
  El UID real se guarda en `creadoPor`; el texto Responsable no concede permisos.
- Reglas desplegadas: los tres roles leen; Propietario y Agente crean únicamente
  con su propio UID, campos permitidos y valores válidos. Actualizar y borrar
  continúan bloqueados, porque no hay un flujo de edición/eliminación aprobado.
- Se mantienen los iconos y la selección simulada de imagen; no se suben fotos.
- Las oportunidades siguen en memoria y no se pueden abrir sin propiedades.

El script `node scripts/verificar_propiedades_remotas.mjs` creó dos fichas
sintéticas, `prueba-persistencia-propietario` y `prueba-persistencia-agente`.
Sus títulos y descripciones aclaran que son pruebas, no ofertas reales. El
script permite repetir la verificación sin sobrescribir documentos existentes.
Comprobó creación por ambos roles, lectura por los tres, denegación a Comprador
para publicar, UID falsificado, precio inválido, campos extra, actualización
no autorizada y lectura anónima. No se eliminaron las fichas de prueba.

El usuario confirmó el 5 de diciembre de 2026 la prueba manual en Web:
publicar desde P-04, recargar e ingresar como Comprador conserva la propiedad
y permite abrir su detalle. El catálogo puede actualizarse con su botón de
recarga; todavía no escucha cambios de otras sesiones en tiempo real.

## Oportunidades persistentes — rama de Julián

La rama `codex/julian-oportunidades-firestore` parte del commit de propiedades
`b898719`. Los PR deben revisarse en orden de dependencia; no se ha hecho push
ni merge de estos cambios desde el asistente.

`FirestoreOportunidadesService` consulta solo `creadoPor == UID` y resuelve la
propiedad asociada por `propiedadId`. La lista muestra carga, vacío, error y
reintento; se puede actualizar desde la barra superior. El formulario espera
confirmación remota antes de regresar y conserva valores ante un fallo. El ID
es estable para reintentos y para editar. Los participantes siguen siendo los
nombres de ejemplo del selector: no representan otras cuentas con acceso.

Solo Agente puede crear, leer y actualizar sus oportunidades. Las reglas
impiden cambiar el creador, consultar datos de otro agente, referenciar un
inmueble inexistente y guardar una comisión o reparto inválidos. No se permite
eliminar. Las consultas se filtran por creador, porque las reglas no filtran
resultados por sí mismas.

Los montos de entrada son pesos enteros; el reparto usa puntos básicos enteros
(50 % = 5000, total = 10000). Se admiten como máximo dos decimales en porcentajes.
El valor de la punta captadora se redondea a centavos; la colocadora recibe el
resto, conservando la comisión total. El 3 % sigue siendo un ejemplo, no un
límite implementado. No se envían pagos ni notificaciones.

Las escrituras usan transacciones y fallan sin conexión, sin encolarse de forma
silenciosa. La edición simultánea del mismo registro por la misma cuenta usa
el último guardado válido; aún no hay un control de versiones presentado al
usuario. Las fuentes en memoria se mantienen exclusivamente para pruebas del
prototipo. No hay SQLite ni consulta sin conexión en esta etapa.

Validación: 36 pruebas locales aprobadas (35 en la suite y la prueba adicional
del formulario remoto), análisis sin incidencias y compilación Web correcta.
`node scripts/verificar_oportunidades_remotas.mjs` verificó creación, edición y
consulta propias; rechazo a otro agente, Comprador, Propietario y anónimos;
y rechazo a reparto inválido, comisión superior a venta, inmueble inexistente
y UID falso. Se conserva la oportunidad sintética
`prueba-persistencia-oportunidad` para la demostración.

Para comprobar aislamiento se creó un segundo agente ficticio:
`inmoconecta.prueba.agente2@example.com`. Sus credenciales y UID están en
`.env.agente2-prueba.json`, con permisos 600 y excluido de Git. No se cambiaron
los roles de las cuentas anteriores ni se eliminaron datos. La prueba remota
requiere ese archivo y `.env.cuentas-prueba.json`, sin imprimir sus secretos.

El usuario confirmó la validación manual en Web el 5 de diciembre de 2026:
crear una oportunidad, cambiar el reparto a 60/40 y volver a ingresar conserva
los valores y no duplica el registro. Comprador y
Propietario no deben ver la acción Oportunidades.

## Preferencias del catálogo — rama de Andrés

El bloque de oportunidades se registró con Julián en `3fe57c6`. Las preferencias
se preparan en `codex/andres-preferencias-catalogo`, basada en ese commit.

`shared_preferences` 2.5.6, mediante `SharedPreferencesAsync`, guarda un único
JSON con ciudad y tipo de inmueble bajo `inmoconecta.catalogo.v1.{uid}`. No se
almacenan contraseñas, tokens ni roles. La preferencia no se borra al cerrar
sesión: se restaura al volver a entrar con la misma cuenta, sin mezclar usuarios.

Se guarda al pulsar **Filtrar**, no al cambiar provisionalmente un selector.
Al entrar se restaura antes de consultar el catálogo y se aplica a sus datos.
Los selectores reflejan el valor restaurado. Seleccionar Todas/Todos y pulsar
Filtrar guarda nuevamente la selección sin restricciones. Los valores antiguos,
corruptos o desconocidos vuelven a opciones válidas. Ante un fallo de lectura o
escritura se muestra un aviso; el filtrado sigue funcionando y se puede volver
a pulsar Filtrar para guardar.

En Web el almacenamiento es local al navegador y al origen (host y puerto).
No se sincroniza entre dispositivos, perfiles de navegador ni direcciones de
prueba con puertos distintos. Borrar datos del sitio elimina estas preferencias.
Esto no implementa SQLite, caché de inmuebles ni acceso sin conexión a Firebase.

El usuario confirmó la validación manual en Web el 5 de diciembre de 2026:
los filtros se conservan al recargar y volver a ingresar, y cada cuenta
mantiene su propia selección. Para
esta prueba usar siempre la misma dirección local.

## SQLite: catálogo con sesión abierta (Julián, validado)

Las preferencias aprobadas quedaron en `d6c77c3`, con autoría de Andrés.
Este bloque se desarrolla en `codex/julian-sqlite-sin-conexion`.

`CatalogoSqliteService` guarda una instantánea del catálogo y su fecha por UID.
`PropiedadesCacheService` consulta primero Firestore y actualiza esa copia.
Ante un error de red o diez segundos sin respuesta utiliza SQLite; distingue
una copia vacía de una copia inexistente. Un rechazo de permisos no permite
usar la copia y trata de eliminarla. No guarda contraseñas ni tokens.
Un fallo al actualizar SQLite no convierte una publicación remota exitosa
en un error: se informa que la copia local no se pudo actualizar.

El catálogo informa la fecha de la copia y bloquea Publicar propiedad y
Oportunidades mientras la muestra. Los filtros y el detalle siguen disponibles.
Actualizar catálogo vuelve a intentar Firestore y habilita las acciones cuando
recupera datos remotos. No hay sincronización ni cola de publicaciones offline.

En Android se usa sqflite; en Web, SQLite WASM con IndexedDB. Los recursos
`web/sqlite3.wasm` y `web/sqflite_sw.js` se generan con
`dart run sqflite_common_ffi_web:setup`. Deben servirse junto con la aplicación.
El almacenamiento Web pertenece al origen y perfil del navegador; borrar los
datos del sitio elimina las copias. La caché es local, no una copia de seguridad.

**Límite de este incremento:** la sesión debe haberse abierto con conexión.
El arranque/recarga completamente offline y las oportunidades en SQLite aún
están pendientes; el perfil de Firebase sigue requiriendo conexión al entrar.

Prueba manual realizada:
1. Ingresar como Propietario o Agente con internet y cargar el catálogo.
2. Sin recargar la pestaña, desconectar internet y pulsar Actualizar catálogo.
3. Esperar hasta diez segundos: revisar el aviso, abrir un detalle y filtrar.
4. Confirmar que Publicar propiedad y Oportunidades están deshabilitados.
5. Reconectar internet y actualizar: el aviso debe desaparecer y las acciones
   habilitarse. Una publicación confirmada también actualiza la copia local.

Validación automática: análisis sin incidencias y 45 pruebas aprobadas,
incluidas aislamiento SQLite por cuenta, copia vacía, falta de copia,
bloqueo de escritura, recuperación y rechazo de permisos.

El usuario confirmó la prueba manual: la copia permite filtrar, bloquea las
acciones y recupera el funcionamiento al reconectar. Commit autorizado con
los datos de Julián.


## Oportunidades en SQLite (Julián, validado)

El catálogo aprobado quedó registrado en `2d9ca32` con autoría de Julián.
Este bloque continúa en la misma rama. `OportunidadesSqliteService` usa una
base independiente `inmoconecta_oportunidades.db`, sin modificar la base del
catálogo, y guarda una instantánea por UID con los inmuebles necesarios para
reconstruir las oportunidades. No depende de otra consulta remota para mostrar
la copia. Se conservan participantes, estado, venta, comisión y porcentajes.

`OportunidadesCacheService` consulta Firestore primero, con límite de diez
segundos para lectura, y usa SQLite únicamente ante fallo de red. La copia
vacía es distinta de una copia inexistente. Los rechazos de permisos no usan
la copia y tratan de eliminarla. Una publicación/edición confirmada actualiza
la copia sin duplicar IDs; un fallo local no presenta el guardado remoto como
fallido. No se encolan escrituras offline.

Ahora el catálogo permite abrir Oportunidades incluso desde su copia local.
En la lista offline se bloquea Nueva oportunidad; pulsar una tarjeta abre un
resumen de solo lectura con venta, comisión, reparto y estado. Al actualizar
con internet desaparece el aviso y vuelve la edición habitual. Esto sustituye
el bloqueo completo de navegación a Oportunidades del incremento anterior.

Prueba manual pendiente (misma dirección http://127.0.0.1:7362):
1. Recargar con internet e ingresar como Agente. Abrir Oportunidades para
   guardar su copia local.
2. Desconectar internet sin recargar la pestaña. Actualizar oportunidades y
   esperar hasta diez segundos. Debe aparecer el aviso con la fecha de copia.
3. Confirmar que Nueva oportunidad está deshabilitada y que una tarjeta abre
   el resumen con el reparto guardado, sin controles para editar.
4. Volver al catálogo, actualizar offline y abrir Oportunidades de nuevo:
   debe seguir siendo posible consultar la copia.
5. Reconectar y actualizar Oportunidades: se recuperan creación y edición.

Verificación: suite previa de 50 pruebas aprobada, más dos nuevas pruebas
aprobadas de reapertura de SQLite y pantalla de solo lectura (52 en total).
Análisis sin incidencias y compilación Web correcta. La sesión debe abrirse
con internet: el arranque completamente offline sigue pendiente.

El usuario confirmó que las oportunidades offline conservan el reparto,
permiten consultar, bloquean crear/editar y recuperan las acciones al
reconectar. Commit autorizado con la identidad de Julián.


## Recuperación de perfil sin conexión (Andrés, validado)

Las oportunidades aprobadas quedaron en `82b87e8`, con autor y committer
`Julianlc324 <julilc324@gmail.com>`. El bloque de sesión continúa en
`codex/andres-sesion-sin-conexion`, validado y autorizado para commit.

`PerfilSqliteService` almacena únicamente UID y rol en una base separada.
No conserva correo, contraseña ni tokens. La identidad debe proceder del SDK
de Firebase Authentication; un registro SQLite por sí solo no abre la sesión.
`PerfilesRepository.resolver` consulta primero el servidor (máximo diez segundos
para la lectura). Si el perfil no existe y hay correo autenticado, recupera la
creación del perfil Comprador mediante la transacción existente. Ya no intenta
una transacción de creación en cada ingreso de un usuario con perfil válido.

Solo ante errores de red se admite una copia válida con el mismo UID, marcada
`soloLectura`. No se usa la copia frente a permisos rechazados, identidad no
autorizada o rol inválido; se intenta eliminarla. Si no existe una copia válida,
se informa que se necesita conexión. Una falla al guardar la copia no bloquea
una sesión validada en servidor y se muestra un aviso.

Mientras el perfil sea local, catálogo y oportunidades leen exclusivamente
SQLite y sus servicios rechazan escrituras, incluso si regresa internet. El
aviso superior permite **Verificar sesión con internet**; al confirmar el perfil
se reconstruye la navegación usando el rol vigente y las fuentes remotas.
Cerrar sesión elimina las rutas privadas. Las copias se conservan separadas
por cuenta para futuras consultas; no se exponen sin identidad restaurada.
El rol local sirve para presentación, no acredita permisos remotos. Una
revocación remota no puede conocerse mientras no haya conexión.

Procedimiento de prueba manual en http://127.0.0.1:7362:
1. Recargar con internet e ingresar como Agente; consultar catálogo y
   oportunidades para preparar sus copias y el perfil local.
2. Volver al catálogo, desconectar internet y recargar la pestaña, manteniendo
   el servidor local en ejecución. Esperar hasta diez segundos para el perfil.
3. Debe aparecer **Sesión recuperada sin conexión**; consultar catálogo,
   filtros y oportunidades. Crear/publicar/editar debe estar bloqueado.
4. Reconectar y actualizar el catálogo: las escrituras continúan bloqueadas
   hasta pulsar **Verificar sesión con internet**.
5. Verificar sesión: desaparece el aviso y se recuperan las acciones del rol.
6. Opcionalmente, cerrar sesión sin conexión: debe volver al formulario y no
   permitir regresar a pantallas privadas; para ingresar de nuevo se necesita red.

Límite Web: la restauración cubre sesión y datos, no la descarga offline de los
recursos de Flutter/Firebase desde un hosting. El servidor local debe seguir
activo y los recursos del SDK deben estar disponibles en el navegador. No se
ha agregado un service worker PWA. El arranque en dispositivo móvil aún debe
validarse cuando esté disponible el entorno Android/iOS.

Validación automática del bloque: 60 pruebas aprobadas, análisis sin
incidencias y compilación Web correcta. Incluye persistencia del perfil al
reabrir SQLite, aislamiento por UID, rechazo de perfiles inválidos, recuperación
del registro, cierre de sesión y bloqueo de escrituras con perfil local.

El usuario confirmó la recuperación de sesión sin conexión: permite consultar,
bloquea las escrituras y habilita las acciones al verificar con internet.
Autorizó el commit con los datos de Andrés.
