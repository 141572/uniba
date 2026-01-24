// ==================== 1. ROUTER CONFIGURATION ====================
// File: lib/routes/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uniba/screens/dashboard/home_screen.dart';

// Import Screens
import '../screens/auth/login_screen.dart';

// Import Services
import '../services/session_service.dart';

class AppRouter {
  static final SessionService _sessionService = SessionService();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,

    // Redirect logic untuk authentication
    redirect: (BuildContext context, GoRouterState state) async {
      final isLoggedIn = await _sessionService.isLoggedIn();
      final isGoingToLogin = state.matchedLocation == '/login';
      final isOnSplash = state.matchedLocation == '/';

      // Jika di splash, biarkan splash handle redirect
      if (isOnSplash) {
        return null;
      }

      // Jika sudah login tapi mau ke login page, redirect ke dashboard
      if (isLoggedIn && isGoingToLogin) {
        return '/dashboard';
      }

      // Jika belum login dan bukan di login page, redirect ke login
      if (!isLoggedIn && !isGoingToLogin) {
        return '/';
      }

      // Biarkan navigasi normal
      return null;
    },

    routes: [
      // Splash Screen
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Dashboard (Protected)
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
    ],

    // Error page
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Halaman tidak ditemukan',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    ),
  );
}
