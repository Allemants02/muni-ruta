import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import 'citizen_colors.dart';
import 'citizen_zone_picker_screen.dart';

class CitizenAuthScreen extends StatefulWidget {
  const CitizenAuthScreen({
    super.key,
    required this.session,
    required this.onAuthenticated,
    this.initiallyRegistering = false,
  });

  final SessionStore session;
  final VoidCallback onAuthenticated;
  final bool initiallyRegistering;

  @override
  State<CitizenAuthScreen> createState() => _CitizenAuthScreenState();
}

class _CitizenAuthScreenState extends State<CitizenAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dni = TextEditingController();
  final _name = TextEditingController();
  final _surnames = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _registering = widget.initiallyRegistering;
  bool _loading = false;
  bool _obscurePassword = true;
  ServiceZone? _zone;
  String? _error;

  @override
  void dispose() {
    _dni.dispose();
    _name.dispose();
    _surnames.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickZone() async {
    final zone = await Navigator.of(context).push<ServiceZone>(
      MaterialPageRoute(
        builder: (_) => CitizenZonePickerScreen(
          api: widget.session.api,
          initialZone: _zone,
        ),
      ),
    );
    if (zone != null && mounted) setState(() => _zone = zone);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_registering && _zone == null) {
      setState(() => _error = 'Selecciona la zona donde recibes el servicio.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = _registering
          ? await widget.session.api.registerCitizen(
              dni: _dni.text,
              name: _name.text,
              surnames: _surnames.text,
              email: _email.text,
              password: _password.text,
              zoneId: _zone!.id,
              deviceName: 'RSU Ciudadano Android',
            )
          : await widget.session.api.loginCitizen(
              email: _email.text,
              password: _password.text,
              deviceName: 'RSU Ciudadano Android',
            );
      await widget.session.saveToken(token, isCitizen: true);
      final citizen = await widget.session.api.citizenMe();
      await widget.session.saveCitizenSession(token, citizen);
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onAuthenticated();
    } on ApiException catch (error) {
      await widget.session.clear();
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        title: Text(_registering ? 'Registro de Ciudadano' : 'RSU Ciudadano'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Icon(
                    Icons.recycling_rounded,
                    color: CitizenColors.primary,
                    size: 62,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _registering ? 'Únete a RSU Ciudadano' : 'Bienvenido',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: CitizenColors.dark,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Juntos por una ciudad más limpia',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 24),
                  if (_registering) ...[
                    TextFormField(
                      controller: _dni,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'DNI',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) => value?.length != 8
                          ? 'Ingresa un DNI válido de 8 dígitos.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombres',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Ingresa tus nombres.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _surnames,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Apellidos',
                        prefixIcon: Icon(Icons.people_outline_rounded),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Ingresa tus apellidos.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    enabled: !_loading,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      return email.contains('@')
                          ? null
                          : 'Ingresa un correo válido.';
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    enabled: !_loading,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Mostrar contraseña'
                            : 'Ocultar contraseña',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      final password = value ?? '';
                      if (password.isEmpty) return 'Ingresa tu contraseña.';
                      if (_registering && password.length < 8) {
                        return 'Usa al menos 8 caracteres.';
                      }
                      return null;
                    },
                  ),
                  if (_registering) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _pickZone,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CitizenColors.primary,
                        side: BorderSide(
                          color: CitizenColors.primary.withValues(alpha: 0.4),
                        ),
                      ),
                      icon: const Icon(Icons.location_on_outlined),
                      label: Text(_zone?.name ?? 'Seleccionar zona'),
                    ),
                    if (_zone != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _zone!.locationLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: CitizenColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_registering ? 'Registrarme' : 'Iniciar sesión'),
                  ),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : _registering
                        ? () => Navigator.of(context).pop()
                        : () => setState(() {
                            _registering = true;
                            _error = null;
                          }),
                    child: Text(
                      _registering
                          ? '¿Ya tienes cuenta? Volver al acceso común'
                          : '¿No tienes cuenta? Regístrate',
                      style: const TextStyle(color: CitizenColors.primary),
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
