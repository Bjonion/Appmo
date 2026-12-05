# InmoConecta

Aplicación móvil para centralizar la publicación y consulta de viviendas usadas
en Colombia. InmoConecta también permite registrar la participación de los
agentes en una oportunidad de venta y calcular de forma transparente la
distribución de la comisión entre la punta captadora y la punta colocadora.

## Información del proyecto

| Dato | Información |
|---|---|
| Curso | Programación Móvil (IF2004) |
| Grupo | 601 |
| Integrantes | Andrés y Julián |
| Plataforma | Flutter para dispositivos móviles |
| Estado | Transición al entregable final: estructura por capas con datos demostrativos |

## Integrantes y pantallas

| ID | Integrante | Rama | Pantalla |
|---|---|---|---|
| P-01 | Andrés | `feature/andres` | Acceso y selección de rol |
| P-02 | Andrés | `feature/andres` | Catálogo con filtros integrados |
| P-03 | Andrés | `feature/andres` | Detalle de propiedad |
| P-04 | Julián | `feature/julian` | Formulario de propiedad |
| P-05 | Julián | `feature/julian` | Lista de oportunidades |
| P-06 | Julián | `feature/julian` | Registro y cálculo de oportunidad |

Cada integrante tiene asignadas tres pantallas. Los dos integrantes deben
realizar commits propios tanto en la documentación como en el código y revisar
el trabajo del compañero mediante Pull Requests.

## Orden de trabajo en Git

El listado siguiente conserva el proceso del primer entregable, ya integrado.
Para el entregable final se utilizan ramas por funcionalidad. La reorganización
inicia en `codex/refactor-estructura-mvvm`, con revisión antes de crear commits
e integración mediante Pull Request revisado por el compañero.

El desarrollo se realizará de forma secuencial para facilitar la revisión y
evitar que ambos integrantes modifiquen al mismo tiempo los archivos centrales
de navegación.

1. Crear `feature/andres` a partir de `main`.
2. Implementar y revisar P-01 a P-03 dentro de `lib/screen/`.
3. Hacer los commits de Andrés únicamente después de aprobar cada paso.
4. Publicar `feature/andres`, abrir un Pull Request hacia `main` y solicitar la
   revisión de Julián.
5. Integrar el Pull Request de Andrés en `main`.
6. Crear `feature/julian` desde la versión actualizada de `main`.
7. Implementar y revisar P-04 a P-06 dentro de `lib/screen/`.
8. Hacer los commits de Julián únicamente después de aprobar cada paso.
9. Publicar `feature/julian`, abrir un Pull Request hacia `main` y solicitar la
   revisión de Andrés.
10. Integrar el Pull Request de Julián en `main` y verificar el recorrido
    completo.

Ningún integrante fusionará su propio Pull Request. Las ramas se crearán en el
momento en que comience el trabajo correspondiente, no de manera simultánea.

## Flujo de navegación

El flujo inicia con el acceso y la selección de un rol demostrativo. Después de
ingresar, el usuario llega al catálogo y puede abrir los recorridos disponibles
para ese rol.

```mermaid
flowchart TD
    P01[P-01 Acceso y rol] -->|Ingresar| P02[P-02 Catálogo y filtros]
    P02 -->|Seleccionar propiedad| P03[P-03 Detalle de propiedad]
    P02 -->|Publicar propiedad| P04[P-04 Formulario de propiedad]
    P02 -->|Ver oportunidades| P05[P-05 Lista de oportunidades]
    P05 -->|Crear o seleccionar| P06[P-06 Registro y cálculo]
```

Todas las pantallas secundarias permitirán regresar mediante `Navigator.pop`.
La publicación estará disponible para propietarios y agentes; las oportunidades
estarán disponibles únicamente para agentes.

## Tabla de navegación

| Desde | Hacia | Acción del usuario | Método de Navigator | Datos que viajan |
|---|---|---|---|---|
| P-01 Acceso y rol | P-02 Catálogo y filtros | Ingresa sus credenciales y selecciona el rol | `Navigator.push` | Rol del usuario |
| P-02 Catálogo y filtros | P-03 Detalle de propiedad | Selecciona una propiedad | `Navigator.push` | Propiedad seleccionada |
| P-02 Catálogo y filtros | P-04 Formulario de propiedad | Presiona Publicar propiedad | `Navigator.push` | Rol del usuario |
| P-02 Catálogo y filtros | P-05 Lista de oportunidades | Presiona Ver oportunidades | `Navigator.push` | Rol del usuario |
| P-05 Lista de oportunidades | P-06 Registro y cálculo | Crea o selecciona una oportunidad | `Navigator.push` | Oportunidad opcional |
| Cualquier pantalla secundaria | Pantalla anterior | Presiona regresar | `Navigator.pop` | Resultado del formulario cuando aplique |

## Decisiones

- El MVP tendrá seis pantallas: tres desarrolladas por Andrés y tres
  desarrolladas por Julián.
- La pantalla inicial será P-01 Acceso y selección de rol.
- P-02 Catálogo será el punto principal de acceso a los recorridos de la
  aplicación después del inicio de sesión.
- Se usará `Navigator.push` para abrir una nueva pantalla y `Navigator.pop`
  para regresar, de acuerdo con las técnicas trabajadas en clase.
- La propiedad seleccionada viajará desde P-02 Catálogo hasta P-03 Detalle de
  propiedad.
- P-06 reunirá el formulario, el cálculo y el resumen de la oportunidad para no
  crear una pantalla de detalle separada en este MVP.
- El primer entregable utilizará datos demostrativos y navegación sencilla. La
  integración con Firebase se realizará en una etapa posterior.
- El primer entregable utilizó una estructura sencilla. Para la entrega final
  se separan presentación, dominio y datos, sin agregar paquetes de navegación
  ni cambiar el diseño.
- Cada pantalla vive ahora en `lib/ui/<funcionalidad>/widgets/`, junto a su
  `view_model/` cuando necesita lógica propia. Sustituye a `lib/screen/`.
- Primero se completará e integrará la rama de Andrés; la rama de Julián se
  creará después desde la nueva versión de `main`.
- La presentación de la sustentación está en
  `docs/presentacion/inmoconecta-presentacion.pptx`, con notas para una
  exposición de aproximadamente ocho minutos y medio, incluida la demo.

## Documentación

La organización vigente y el alcance de esta primera migración están en
[`docs/estructura.md`](docs/estructura.md). El proyecto Firebase comunicado es
`inmoconecta-714c1`; Android y Web están vinculados y Firebase se inicializa al
arrancar. El acceso está conectado a Authentication y al perfil de Firestore;
Firestore está creado en `us-east1` con reglas de perfil propio desplegadas.
Correo y contraseña están habilitados y el formulario permite registrar cuentas
Comprador con su perfil inicial. Hay tres cuentas de prueba verificadas
por API. El usuario confirmó ingreso, sesión al recargar y cierre de sesión en
navegador para los tres roles. La prueba Android sigue pendiente. El catálogo y el registro de propiedades
están conectados a Firestore. Las oportunidades también se guardan en la nube
y cada agente consulta y modifica únicamente las propias. Los filtros del catálogo
se recuerdan localmente por cuenta al pulsar Filtrar.
La configuración local necesaria se documenta en [`docs/firebase.md`](docs/firebase.md).

La definición del MVP se almacenará en
[`docs/definicion.md`](docs/definicion.md). Allí estarán los requerimientos, las
reglas de negocio, el modelo de datos, las historias de usuario y el mapa de
navegación.

Los mockups se almacenarán en [`docs/mockup/`](docs/mockup/), con una imagen
por cada pantalla y nombres relacionados con los identificadores P-01 a P-06.

La preparación de la sustentación está centralizada en
[`docs/presentacion/`](docs/presentacion/). Allí se encuentran el PowerPoint,
el guion de exposición, la guía de marca y los recursos visuales. Las guías de comprensión del
código para Andrés y Julián están en [`docs/guias/`](docs/guias/).

## Capturas

### P-01 Acceso y selección de rol

![Mockup de acceso y selección de rol](docs/mockup/p01-acceso.png)

### P-02 Catálogo con filtros integrados

![Mockup del catálogo con filtros integrados](docs/mockup/p02-catalogo.png)

### P-03 Detalle de propiedad

![Mockup del detalle de propiedad](docs/mockup/p03-detalle-propiedad.png)

### P-04 Formulario de propiedad

![Mockup del formulario de propiedad](docs/mockup/p04-formulario-propiedad.png)

### P-05 Lista de oportunidades

![Mockup de la lista de oportunidades](docs/mockup/p05-oportunidades.png)

### P-06 Registro y cálculo de oportunidad

![Mockup del registro y cálculo de oportunidad](docs/mockup/p06-registro-oportunidad.png)

Los seis mockups del primer entregable se encuentran aprobados y documentados.

## Cambios respecto al diseño

El alcance inicial de doce pantallas se redujo a un MVP de seis pantallas para
este proyecto. Se conservaron el login y los roles, el flujo de lista a detalle,
los formularios de propiedad y oportunidad y el cálculo de comisiones. Las
funciones aplazadas se registran en `docs/definicion.md`.

### Catálogo local con SQLite — validado

La rama `codex/julian-sqlite-sin-conexion` añade una copia del catálogo por
cuenta. Con la sesión ya abierta, permite consultar y filtrar esa copia al
perder conexión, muestra su fecha y bloquea las escrituras.
Al reconectar, Actualizar catálogo recupera los datos remotos.
La recuperación de sesión sin conexión está validada manualmente. La copia de oportunidades
está validada manualmente (ver el bloque siguiente).
Detalles y prueba manual en [docs/firebase.md](docs/firebase.md).

### Oportunidades en SQLite — validado

El agente puede consultar su última lista de oportunidades y el reparto de
comisión sin conexión. Nueva oportunidad y edición se bloquean mientras se
muestra la copia local. Actualizar oportunidades recupera los datos remotos.
Este bloque fue probado y aprobado por el usuario para el commit de Julián.

### Recuperación de sesión sin conexión — validado (Andrés)

Con una identidad conservada por Firebase y un perfil consultado previamente,
la aplicación puede recuperar el perfil local y abrir las copias SQLite en
modo de solo consulta. **Verificar sesión con internet** comprueba el perfil
remoto antes de volver a permitir escrituras. Sin sesión previa o sin copia
válida, se requiere conexión. No se guardan contraseñas ni tokens propios.
En Web esto requiere que el navegador pueda cargar los recursos de la app;
no se ha implementado instalación PWA ni un nuevo service worker de la app.

### API REST: referencia en dólares

P-03 conserva el precio principal en COP y añade un equivalente orientativo en
USD, tasa y fecha. Usa [ExchangeRate-API](https://www.exchangerate-api.com/docs/free)
sin clave. Incluye carga, error, reintento manual y enlace de atribución.
La tasa se reutiliza en memoria durante 24 horas; no altera precios ni comisiones.
Sin red y sin tasa en memoria, el detalle sigue disponible con un aviso.
