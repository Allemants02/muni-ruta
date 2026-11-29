import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/data/session_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../citizen/citizen_auth_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.session,
    required this.onAuthenticated,
  });

  final SessionStore session;
  final VoidCallback onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final account = await widget.session.api.loginAny(
        email: _email.text,
        password: _password.text,
        deviceName: 'MuniRuta',
      );

      await widget.session.saveToken(
        account.token,
        isCitizen: account.isCitizen,
      );
      if (account.isCitizen) {
        final citizen = await widget.session.api.citizenMe();
        await widget.session.saveCitizenSession(account.token, citizen);
      } else {
        final driver = await widget.session.api.me();
        await widget.session.saveSession(account.token, driver);
      }
      if (mounted) widget.onAuthenticated();
    } on ApiException catch (error) {
      await widget.session.clear();
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editServer() async {
    final controller = TextEditingController(text: widget.session.apiBaseUrl);
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _ServerSettingsSheet(controller: controller),
      ),
    );
    controller.dispose();

    if (value == null || !mounted) return;
    await widget.session.saveApiBaseUrl(value);
    if (mounted) showMunicipalMessage(context, 'Servidor municipal guardado.');
  }

  Future<void> _openCitizenRegistration() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CitizenAuthScreen(
          session: widget.session,
          onAuthenticated: widget.onAuthenticated,
          initiallyRegistering: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Stack(
        children: [
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                color: AppColors.lime.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: width > 620 ? 440 : 500,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const MunicipalMark(size: 54),
                          const SizedBox(width: 13),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MuniRuta',
                                style: TextStyle(
                                  fontSize: 24,
                                  height: 1,
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'SERVICIOS MUNICIPALES',
                                style: TextStyle(
                                  color: AppColors.green.withValues(alpha: 0.8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Configurar servidor',
                            onPressed: _editServer,
                            icon: const Icon(Icons.tune_rounded),
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 54),
                      Container(
                        width: 46,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      const SizedBox(height: 19),
                      const Text(
                        'Tu ciudad, en\nmovimiento.',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 37,
                          fontWeight: FontWeight.w900,
                          height: 1.12,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ingresa a tu jornada y hagamos juntos una ciudad más limpia.',
                        style: TextStyle(
                          color: AppColors.muted,
                          height: 1.55,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Acceso de trabajadores y ciudadanos',
                                  style: TextStyle(
                                    color: AppColors.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                TextFormField(
                                  controller: _email,
                                  enabled: !_loading,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  decoration: const InputDecoration(
                                    labelText: 'Correo electrónico',
                                    prefixIcon: Icon(
                                      Icons.alternate_email_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    final email = value?.trim() ?? '';
                                    if (email.isEmpty || !email.contains('@')) {
                                      return 'Ingresa un correo válido.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 13),
                                TextFormField(
                                  controller: _password,
                                  enabled: !_loading,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _login(),
                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Mostrar contraseña'
                                          : 'Ocultar contraseña',
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) =>
                                      value == null || value.isEmpty
                                      ? 'Ingresa tu contraseña.'
                                      : null,
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 15),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEFED),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          color: AppColors.red,
                                          size: 19,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _error!,
                                            style: const TextStyle(
                                              color: AppColors.red,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _loading ? null : _login,
                                  child: _loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text('Ingresar a MuniRuta'),
                                            SizedBox(width: 9),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 19,
                                            ),
                                          ],
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _loading ? null : _openCitizenRegistration,
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: const Text('Crear cuenta ciudadana'),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            color: AppColors.green,
                            size: 16,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'El sistema abrirá el espacio correspondiente a tu cuenta.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted.withValues(alpha: 0.95),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServerSettingsSheet extends StatelessWidget {
  const _ServerSettingsSheet({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        22,
        12,
        22,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Servidor municipal',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'En el emulador Android usa 10.0.2.2 para acceder a tu computadora. Incluye /api/v1 al final.',
            style: TextStyle(color: AppColors.muted, height: 1.45),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'URL base de la API',
              hintText: MunicipalApi.defaultBaseUrl,
              prefixIcon: Icon(Icons.link_rounded),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final uri = Uri.tryParse(controller.text.trim());
              if (uri == null ||
                  !uri.hasScheme ||
                  uri.host.isEmpty ||
                  !['http', 'https'].contains(uri.scheme)) {
                showMunicipalMessage(
                  context,
                  'Ingresa una dirección HTTP o HTTPS válida.',
                );
                return;
              }
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Guardar servidor'),
          ),
        ],
      ),
    );
  }
}
