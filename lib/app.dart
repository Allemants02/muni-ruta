import 'package:flutter/material.dart';

import 'core/data/session_store.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/citizen/citizen_shell.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/driver_shell.dart';

class MuniRutaApp extends StatefulWidget {
  const MuniRutaApp({super.key, required this.session});

  final SessionStore session;

  @override
  State<MuniRutaApp> createState() => _MuniRutaAppState();
}

class _MuniRutaAppState extends State<MuniRutaApp> {
  late Future<bool> _sessionReady;

  @override
  void initState() {
    super.initState();
    _sessionReady = _restoreSession();
  }

  Future<bool> _restoreSession() async {
    final token = widget.session.token;
    if (token == null) return false;

    try {
      if (widget.session.isCitizen) {
        final citizen = await widget.session.api.citizenMe();
        await widget.session.saveCitizen(citizen);
        return true;
      }

      final driver = await widget.session.api.me();
      await widget.session.saveDriver(driver);
      return true;
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await widget.session.clear();
        return false;
      }

      return true;
    }
  }

  void _authenticated() {
    setState(() {
      _sessionReady = Future.value(true);
    });
  }

  void _signedOut() {
    setState(() {
      _sessionReady = Future.value(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MuniRuta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FutureBuilder<bool>(
        future: _sessionReady,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _LaunchScreen();
          }

          if (snapshot.data == true) {
            if (widget.session.isCitizen) {
              return CitizenShell(
                session: widget.session,
                onSignedOut: _signedOut,
              );
            }

            return DriverShell(
              session: widget.session,
              onSignedOut: _signedOut,
            );
          }

          return LoginScreen(
            session: widget.session,
            onAuthenticated: _authenticated,
          );
        },
      ),
    );
  }
}

class _LaunchScreen extends StatelessWidget {
  const _LaunchScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MunicipalMark(size: 66),
            SizedBox(height: 18),
            Text(
              'MuniRuta',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MunicipalMark extends StatelessWidget {
  const MunicipalMark({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) => _MunicipalMark(size: size);
}

class _MunicipalMark extends StatelessWidget {
  const _MunicipalMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.green, AppColors.mint],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Icon(Icons.eco_rounded, color: Colors.white, size: size * 0.58),
    );
  }
}
