import '../view_model/acceso_view_model.dart';
import '../../../domain/models/error_autenticacion.dart';

import 'package:flutter/material.dart';
import 'package:appflutter/ui/catalogo/widgets/catalogo_pantalla.dart';

class AccesoPantalla extends StatefulWidget {
  const AccesoPantalla({super.key, this.ingresar, this.registrar});

  final Future<void> Function(String correo, String clave)? ingresar;
  final Future<void> Function(String correo, String clave)? registrar;

  @override
  State<AccesoPantalla> createState() => _AccesoPantallaState();
}

class _AccesoPantallaState extends State<AccesoPantalla> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  final _viewModel = AccesoViewModel();
  List<String> get _roles => _viewModel.roles;
  String get _rolSeleccionado => _viewModel.rolSeleccionado;
  set _rolSeleccionado(String valor) => _viewModel.rolSeleccionado = valor;
  bool get _ocultarContrasena => _viewModel.ocultarContrasena;
  set _ocultarContrasena(bool valor) => _viewModel.ocultarContrasena = valor;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  bool _enviando = false;
  bool _registro = false;
  String? _error;

  Future<void> _ingresar() async {
    if (_enviando) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.ingresar != null) {
      setState(() {
        _enviando = true;
        _error = null;
      });
      try {
        await (_registro ? widget.registrar! : widget.ingresar!)(
          _correoController.text,
          _contrasenaController.text,
        );
      } catch (e) {
        if (mounted) {
          setState(() {
            _error = e is ErrorAutenticacion
                ? e.mensaje
                : 'No fue posible ingresar. Intenta de nuevo.';
          });
        }
      } finally {
        if (mounted) setState(() => _enviando = false);
      }
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CatalogoPantalla(rol: _rolSeleccionado),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const _EncabezadoMarca(),
                  const SizedBox(height: 28),
                  Card(
                    elevation: 3,
                    shadowColor: Colors.black12,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _correoController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                hintText: 'tu@correo.com',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: _viewModel.validarCorreo,
                            ),
                            const SizedBox(height: 18),
                            TextFormField(
                              controller: _contrasenaController,
                              obscureText: _ocultarContrasena,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  tooltip: _ocultarContrasena
                                      ? 'Mostrar contraseña'
                                      : 'Ocultar contraseña',
                                  onPressed: () {
                                    setState(() {
                                      _ocultarContrasena = !_ocultarContrasena;
                                    });
                                  },
                                  icon: Icon(
                                    _ocultarContrasena
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: _viewModel.validarContrasena,
                            ),
                            const SizedBox(height: 18),
                            if (widget.ingresar == null)
                              DropdownButtonFormField<String>(
                                initialValue: _rolSeleccionado,
                                decoration: const InputDecoration(
                                  labelText: 'Selecciona tu rol',
                                  prefixIcon: Icon(Icons.people_outline),
                                  border: OutlineInputBorder(),
                                ),
                                items: _roles
                                    .map(
                                      (rol) => DropdownMenuItem<String>(
                                        value: rol,
                                        child: Text(rol),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (rol) {
                                  if (rol != null) {
                                    setState(() {
                                      _rolSeleccionado = rol;
                                    });
                                  }
                                },
                              ),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: _enviando ? null : _ingresar,
                                child: Text(
                                  _enviando
                                      ? 'Procesando…'
                                      : (_registro
                                            ? 'Crear cuenta'
                                            : 'Ingresar'),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            if (widget.registrar != null)
                              TextButton(
                                onPressed: _enviando
                                    ? null
                                    : () => setState(() {
                                        _registro = !_registro;
                                        _error = null;
                                        _contrasenaController.clear();
                                        _formKey.currentState?.reset();
                                      }),
                                child: Text(
                                  _registro
                                      ? 'Ya tengo cuenta'
                                      : 'Crear una cuenta',
                                ),
                              ),
                            if (_registro)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: Text(
                                  'Tu cuenta se creará como Comprador. Los roles de propietario y agente requieren autorización del equipo.',
                                ),
                              ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  _error!,
                                  semanticsLabel: _error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF4FA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Color(0xFF0E4775),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      widget.ingresar == null
                                          ? 'Modo demostración: el rol define las opciones disponibles.'
                                          : 'Ingresa con tu cuenta. Las opciones disponibles dependen del rol de tu perfil.',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EncabezadoMarca extends StatelessWidget {
  const _EncabezadoMarca();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: const BoxDecoration(
            color: Color(0xFFE2F4F3),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.house_outlined,
            size: 62,
            color: Color(0xFF0E4775),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'InmoConecta',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: const Color(0xFF0E4775),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Encuentra y conecta oportunidades',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: const Color(0xFF424B55)),
        ),
      ],
    );
  }
}
