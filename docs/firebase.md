# Configuración de Firebase

## Estado del paso inicial

- Proyecto `inmoconecta-714c1`, con acceso verificado mediante Firebase CLI.
- Android (`com.example.appflutter`) y Web registrados con FlutterFire CLI 1.5.0.
- `firebase_core` 5.2.0 inicializa Firebase antes de mostrar la aplicación.
- El acceso y los datos siguen siendo demostrativos; no se implementaron Authentication, Firestore ni Storage.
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

## Siguiente etapa

En `codex/andres-authentication` se preparó la base de Authentication con
`firebase_auth` 7.1.0: identidad sin contraseña, contrato de servicio,
adaptador Firebase y repositorio con validación y errores en español.
La capa permite registro, ingreso, cambios de sesión y cierre de sesión.
Todavía no está conectada a los widgets: las pantallas siguen en modo demo.

El adaptador usa las operaciones oficiales del SDK. Las pruebas del repositorio
utilizan un servicio de prueba y no crean usuarios reales. Falta validar el
adaptador contra Firebase o su emulador y comprobar si el proveedor de correo
y contraseña está habilitado en el proyecto; no se ha modificado ese ajuste.

El siguiente paso será conectar el formulario y resolver el perfil con su rol
persistido. El selector demostrativo no debe conceder permisos a una cuenta.
El registro de Firebase crea también una sesión, por lo que se deberá completar
el perfil antes de permitir acceso al catálogo. Los demás servicios se
abordarán por etapas. No se almacenarán contraseñas en SQLite ni preferencias.

## Referencias

- [Configuración oficial de Flutter y Firebase](https://firebase.google.com/docs/flutter/setup).
- [Referencia de Firebase CLI](https://firebase.google.com/docs/cli).
- [Authentication con correo y contraseña](https://firebase.google.com/docs/auth/flutter/password-auth).
