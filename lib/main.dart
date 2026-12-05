import 'data/service/local/perfil_sqlite_service.dart';
import 'data/service/local/oportunidades_sqlite_service.dart';
import 'data/service/oportunidades_cache_service.dart';
import 'data/service/local/catalogo_sqlite_service.dart';
import 'data/service/local/sqlite/factory.dart';
import 'data/service/propiedades_cache_service.dart';
import 'data/repository/preferencias_catalogo_repository.dart';
import 'data/service/local/preferencias_local_service.dart';
import 'data/repository/oportunidades_repository.dart';
import 'data/service/remote/firestore_oportunidades_service.dart';
import 'data/repository/propiedades_repository.dart';
import 'data/service/remote/firestore_propiedades_service.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'data/repository/autenticacion_repository.dart';
import 'data/repository/perfiles_repository.dart';
import 'data/service/remote/firebase_autenticacion_service.dart';
import 'data/service/remote/firestore_perfiles_service.dart';
import 'ui/sesion/view_model/sesion_view_model.dart';
import 'ui/sesion/widgets/sesion_pantalla.dart';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:appflutter/firebase_options.dart';
import 'package:appflutter/ui/acceso/widgets/acceso_pantalla.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final cacheCatalogo = CatalogoSqliteService(sqliteFactory);
  final cacheOportunidades = OportunidadesSqliteService(sqliteFactory);
  final sesion = SesionViewModel(
    AutenticacionRepository(
      FirebaseAutenticacionService(FirebaseAuth.instance),
    ),
    PerfilesRepository(FirestorePerfilesService(FirebaseFirestore.instance), local: PerfilSqliteService(sqliteFactory)),
  );
  runApp(
    MainApp(
      inicio: SesionPantalla(
        sesion: sesion,
        preferencias: (uid) =>
            PreferenciasCatalogoRepository(PreferenciasLocalService(), uid),
        oportunidades: (uid) => OportunidadesRepository(
          OportunidadesCacheService(FirestoreOportunidadesService(FirebaseFirestore.instance, uid), cacheOportunidades, uid, soloLectura: sesion.perfil?.soloLectura ?? true),
        ),
        propiedades: (uid) => PropiedadesRepository(
          PropiedadesCacheService(
            FirestorePropiedadesService(FirebaseFirestore.instance, uid),
            cacheCatalogo, uid, soloLectura: sesion.perfil?.soloLectura ?? true,
          ),
        ),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.inicio = const AccesoPantalla()});

  // Las pruebas históricas inyectan el prototipo; main utiliza la sesión real.
  final Widget inicio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InmoConecta',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E4775),
          primary: const Color(0xFF0E4775),
          secondary: const Color(0xFF25A7A3),
          surface: const Color(0xFFFFFCF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFCF8),
        useMaterial3: true,
      ),
      home: inicio,
    );
  }
}
