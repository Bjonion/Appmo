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
bloqueante sobre la fuente CupertinoIcons; falta verificar el arranque y la
visualización en un dispositivo o navegador.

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
propiedades y oportunidades todavía son datos demostrativos en memoria.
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
distintos roles y UID, que siguen pendientes.

```sh
firebase firestore:databases:get '(default)' --project inmoconecta-714c1 --non-interactive
firebase deploy --only firestore:rules --project inmoconecta-714c1 --non-interactive
```

### Requisitos restantes para la prueba real

1. Verificar/habilitar correo y contraseña en Authentication.
2. Crear cuentas de prueba y sus documentos `usuarios/{uid}` desde un entorno
   administrativo confiable. No permitir que el cliente se asigne `Agente`.
3. Probar lectura del perfil propio, denegación de perfiles ajenos y escrituras.
4. Ejecutar pruebas reales de acceso, restauración y cierre de sesión.

`firestore.rules` está desplegado para esta etapa: permite obtener el
perfil propio y deniega escrituras y otras colecciones. No son todavía las
reglas finales para propiedades y oportunidades. El registro de cuentas y el
provisionamiento de perfiles se implementarán en el siguiente paso; el método
de registro del repositorio aún no tiene un formulario conectado.

## Referencias

- [Configuración oficial de Flutter y Firebase](https://firebase.google.com/docs/flutter/setup).
- [Referencia de Firebase CLI](https://firebase.google.com/docs/cli).
- [Authentication con correo y contraseña](https://firebase.google.com/docs/auth/flutter/password-auth).
- [Ubicaciones de Firestore](https://firebase.google.com/docs/firestore/locations).
