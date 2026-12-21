import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/simple_pages.dart';
import '../features/admin/presentation/admin_dashboard_page.dart';
import '../features/admin/presentation/admin_page.dart';
import '../features/admin/presentation/admin_pengajuan_page.dart';
import '../features/admin/presentation/kelola_layanan_page.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/guidance/presentation/guidance_tab_page.dart';
import '../features/guidance/presentation/pertanyaan_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/kebutuhan/presentation/kebutuhan_page.dart';
import '../features/result/presentation/hasil_page.dart';
import '../features/services/presentation/service_list_page.dart';
import 'shell.dart';

/// Navigasi IPS Guide - Minggu 15.
/// Mendukung alur bisnis inti, riwayat, Multi-Role,
/// Dashboard Admin, dan pengelolaan pengajuan warga.
///
/// Guard navigasi menggunakan autentikasi dan role.
/// Keamanan data tetap ditentukan oleh Firestore Rules.
final routerProvider = Provider<GoRouter>((ref) {
  final pemicu = ValueNotifier<int>(0);

  ref.listen<AuthState>(authControllerProvider, (_, _) => pemicu.value++);

  ref.onDispose(pemicu.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: pemicu,

    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final diLogin = state.matchedLocation == '/login';

      // Status autentikasi belum diketahui.
      if (auth.status == AuthStatus.memuat) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }

      final diSplash = state.matchedLocation == '/splash';

      // Pengguna belum login.
      if (auth.status != AuthStatus.masuk) {
        return diLogin ? null : '/login';
      }

      // Pengguna sudah login.
      if (diLogin || diSplash) return '/';

      // Seluruh halaman Admin hanya untuk role Admin.
      if (state.matchedLocation.startsWith('/admin') && !auth.isAdmin) {
        return '/';
      }

      return null;
    },

    routes: [
      // Halaman Splash.
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),

      ShellRoute(
        builder: (context, state, child) {
          final path = state.uri.path;
          final int index;

          if (path.startsWith('/layanan')) {
            index = 1;
          } else if (path.startsWith('/panduan')) {
            index = 2;
          } else if (path.startsWith('/riwayat')) {
            index = 3;
          } else {
            index = 0;
          }

          return AdaptiveShell(selectedIndex: index, child: child);
        },

        routes: [
          // Halaman Beranda.
          GoRoute(
            path: '/',
            name: 'beranda',
            builder: (context, state) => const HomePage(),
          ),

          // Halaman daftar layanan.
          GoRoute(
            path: '/layanan',
            name: 'layanan',
            builder: (context, state) => const ServiceListPage(),
          ),

          // Halaman panduan.
          GoRoute(
            path: '/panduan',
            name: 'panduan',
            builder: (context, state) => const GuidanceTabPage(),
          ),

          // Halaman form pengiriman kebutuhan.
          GoRoute(
            path: '/kebutuhan',
            name: 'kebutuhan',
            builder: (context, state) => KebutuhanPage(
              initialServiceId: state.uri.queryParameters['serviceId'],
            ),
          ),

          // Halaman Riwayat Kebutuhan.
          GoRoute(
            path: '/riwayat',
            name: 'riwayat',
            builder: (context, state) => const KebutuhanPage(riwayat: true),
          ),
        ],
      ),

      // Halaman login.
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),

      // Halaman pertanyaan panduan.
      GoRoute(
        path: '/panduan/:serviceId',
        name: 'pertanyaan',
        builder: (context, state) =>
            PertanyaanPage(serviceId: state.pathParameters['serviceId'] ?? ''),
      ),

      // Halaman hasil panduan.
      GoRoute(
        path: '/hasil',
        name: 'hasil',
        builder: (context, state) => const HasilPage(),
      ),

      // Halaman utama administrasi.
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => const AdminPage(),
        routes: [
          // Minggu 15 - Dashboard Admin.
          GoRoute(
            path: 'dashboard',
            name: 'admin-dashboard',
            builder: (context, state) => const AdminDashboardPage(),
          ),

          // Minggu 15 - Pengajuan Warga.
          GoRoute(
            path: 'pengajuan',
            name: 'admin-pengajuan',
            builder: (context, state) => const AdminPengajuanPage(),
          ),

          // Pengelolaan basis pengetahuan layanan.
          GoRoute(
            path: ':serviceId',
            name: 'admin-layanan',
            builder: (context, state) => KelolaLayananPage(
              serviceId: state.pathParameters['serviceId'] ?? '',
            ),
          ),
        ],
      ),
    ],

    errorBuilder: (context, state) => const NotFoundPage(),
  );
});
