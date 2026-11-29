import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/data/session_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../history/trip_history_screen.dart';
import '../home/today_screen.dart';
import '../map/current_trip_screen.dart';
import '../schedules/schedule_list_screen.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({
    super.key,
    required this.session,
    required this.onSignedOut,
  });

  final SessionStore session;
  final VoidCallback onSignedOut;

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _index = 0;
  int _revision = 0;
  bool _signingOut = false;

  void _refreshApp() => setState(() => _revision++);

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    String? message;
    try {
      await widget.session.api.logout();
    } on ApiException catch (error) {
      message = error.message;
    } finally {
      await widget.session.clear();
    }

    if (!mounted) return;
    widget.onSignedOut();
    if (message != null) showMunicipalMessage(context, message);
  }

  Future<void> _configureServer() async {
    final controller = TextEditingController(text: widget.session.apiBaseUrl);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Servidor municipal'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'URL base de la API',
            hintText: MunicipalApi.defaultBaseUrl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (value == null) return;
    await widget.session.saveApiBaseUrl(value);
    _refreshApp();
    if (mounted) showMunicipalMessage(context, 'Servidor municipal guardado.');
  }

  void _showProfile() {
    final driver = widget.session.driver;
    if (driver == null) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.lime,
                    child: Text(
                      driver.firstName.characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driver.fullName,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          driver.email,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (driver.license != null)
                _ProfileRow(
                  icon: Icons.badge_outlined,
                  label: 'Licencia',
                  value: driver.license!,
                ),
              _ProfileRow(
                icon: Icons.phone_outlined,
                label: 'Teléfono',
                value: driver.phone ?? 'Sin teléfono registrado',
              ),
              _ProfileRow(
                icon: Icons.domain_outlined,
                label: 'Entidad',
                value: 'Servicios municipales',
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _configureServer();
                },
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Configurar servidor'),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _signingOut
                    ? null
                    : () {
                        Navigator.pop(context);
                        _signOut();
                      },
                icon: const Icon(Icons.logout_rounded),
                label: Text(_signingOut ? 'Cerrando sesión…' : 'Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = widget.session.driver;
    final pages = [
      TodayScreen(
        key: ValueKey('today-$_revision'),
        session: widget.session,
        onRefreshAll: _refreshApp,
        onShowSchedule: () => setState(() => _index = 1),
        onShowMap: () => setState(() => _index = 2),
      ),
      ScheduleListScreen(
        key: ValueKey('schedules-$_revision'),
        session: widget.session,
        onChanged: _refreshApp,
      ),
      CurrentTripScreen(
        key: ValueKey('map-$_revision'),
        session: widget.session,
        onChanged: _refreshApp,
      ),
      TripHistoryScreen(
        key: ValueKey('history-$_revision'),
        session: widget.session,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const MunicipalMark(size: 36),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MuniRuta',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'OPERACIÓN MUNICIPAL',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Perfil del conductor',
            onPressed: _showProfile,
            padding: const EdgeInsets.only(right: 20, left: 12),
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.lime,
              child: Text(
                driver?.firstName.characters.first.toUpperCase() ?? 'M',
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Mi día',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Recorrido',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Historial',
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Icon(icon, size: 19, color: AppColors.green),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppColors.muted)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
