import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/municipal_widgets.dart';
import 'citizen_colors.dart';
import 'citizen_home_screen.dart';
import 'citizen_history_screen.dart';
import 'citizen_zone_picker_screen.dart';

class CitizenShell extends StatefulWidget {
  const CitizenShell({
    super.key,
    required this.session,
    required this.onSignedOut,
  });

  final SessionStore session;
  final VoidCallback onSignedOut;

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  int _index = 0;
  int _revision = 0;
  bool _signingOut = false;

  Future<void> _selectZone() async {
    final selectedZone = await Navigator.of(context).push<ServiceZone>(
      MaterialPageRoute(
        builder: (_) => CitizenZonePickerScreen(
          api: widget.session.api,
          initialZone: widget.session.citizen?.zone,
        ),
      ),
    );
    if (selectedZone == null || !mounted) return;

    try {
      await widget.session.api.updateCitizenZone(selectedZone.id);
      final citizen = widget.session.citizen;
      if (citizen != null) {
        final token = widget.session.token;
        if (token == null) {
          throw const ApiException(
            'La sesión ciudadana ya no está disponible.',
          );
        }
        await widget.session.saveCitizenSession(
          token,
          citizen.copyWith(zone: selectedZone),
        );
      }
      if (mounted) {
        setState(() => _revision++);
        showMunicipalMessage(context, 'Zona municipal actualizada.');
      }
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    String? message;
    try {
      await widget.session.api.logoutCitizen();
    } on ApiException catch (error) {
      message = error.message;
    } finally {
      await widget.session.clear();
    }

    if (!mounted) return;
    widget.onSignedOut();
    if (message != null) showMunicipalMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final citizen = widget.session.citizen;
    final name = citizen?.name.trim() ?? '';
    final pages = [
      CitizenHomeScreen(
        key: ValueKey('citizen-home-$_revision'),
        session: widget.session,
      ),
      CitizenHistoryScreen(
        key: ValueKey('citizen-history-$_revision'),
        session: widget.session,
      ),
      _CitizenProfileScreen(
        citizen: citizen,
        onSelectZone: _selectZone,
        onSignOut: _signOut,
        signingOut: _signingOut,
      ),
    ];

    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        title: const Text('RSU Ciudadano'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              foregroundColor: CitizenColors.primary,
              child: Text(
                name.isEmpty ? 'C' : name.characters.first.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        backgroundColor: Colors.white,
        indicatorColor: CitizenColors.pale,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.muted),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: CitizenColors.primary,
            ),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded, color: AppColors.muted),
            selectedIcon: Icon(
              Icons.history_rounded,
              color: CitizenColors.primary,
            ),
            label: 'Historial',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: AppColors.muted),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: CitizenColors.primary,
            ),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _CitizenProfileScreen extends StatelessWidget {
  const _CitizenProfileScreen({
    required this.citizen,
    required this.onSelectZone,
    required this.onSignOut,
    required this.signingOut,
  });

  final CitizenProfile? citizen;
  final VoidCallback onSelectZone;
  final VoidCallback onSignOut;
  final bool signingOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Mi perfil',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: CitizenColors.dark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  citizen?.fullName ?? 'Ciudadano',
                  style: const TextStyle(
                    color: CitizenColors.dark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(citizen?.email ?? ''),
                const SizedBox(height: 4),
                Text('DNI: ${citizen?.dni ?? ''}'),
                const Divider(height: 26),
                const Text(
                  'Zona de servicio',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(citizen?.zone?.name ?? 'Sin zona seleccionada'),
                Text(
                  citizen?.zone?.locationLabel ?? '',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onSelectZone,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CitizenColors.primary,
                    side: BorderSide(
                      color: CitizenColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Cambiar mi zona'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: signingOut ? null : onSignOut,
          style: FilledButton.styleFrom(
            backgroundColor: CitizenColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: Text(signingOut ? 'Cerrando sesión…' : 'Cerrar sesión'),
        ),
      ],
    );
  }
}
