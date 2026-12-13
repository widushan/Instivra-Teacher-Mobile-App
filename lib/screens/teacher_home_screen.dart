import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../models/teacher_user.dart';
import '../services/auth_service.dart';
import '../services/teacher_api_service.dart';
import 'landing_screen.dart';
import 'tabs/classes_tab.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/income_payments_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/students_tab.dart';

/// Authenticated Teacher Portal Shell with a floating capsule Bottom Navigation Bar
/// (5 tabs: Home, Classes, Students, Income, Profile).
class TeacherHomeScreen extends StatefulWidget {
  final AuthService authService;
  final TeacherUser user;

  const TeacherHomeScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  late final TeacherApiService _teacherApi;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _teacherApi = TeacherApiService(widget.authService.api);
  }

  Future<void> _handleLogout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LandingScreen(authService: widget.authService),
      ),
      (route) => false,
    );
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardTab(
        teacherApi: _teacherApi,
        user: widget.user,
        onOpenClassesTab: () => _selectTab(1),
        onOpenIncomeTab: () => _selectTab(3),
        onUnauthorized: _handleLogout,
      ),
      ClassesTab(
        teacherApi: _teacherApi,
        onUnauthorized: _handleLogout,
      ),
      StudentsTab(
        teacherApi: _teacherApi,
        onUnauthorized: _handleLogout,
      ),
      IncomePaymentsTab(
        teacherApi: _teacherApi,
        onUnauthorized: _handleLogout,
      ),
      ProfileTab(
        authService: widget.authService,
        teacherApi: _teacherApi,
        user: widget.user,
        onLogout: _handleLogout,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: _FloatingTeacherNavBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
      ),
    );
  }
}

class _FloatingTeacherNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingTeacherNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = <_NavItem>[
    _NavItem(
      label: 'Home',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    _NavItem(
      label: 'Classes',
      icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded,
    ),
    _NavItem(
      label: 'Students',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
    ),
    _NavItem(
      label: 'Income',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _NavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.brand200.withValues(alpha: 0.75),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkForest.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_items.length, (idx) {
              final item = _items[idx];
              final isActive = currentIndex == idx;

              return Expanded(
                flex: isActive ? 2 : 1,
                child: GestureDetector(
                  onTap: () => onTap(idx),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    height: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.darkForest
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? item.activeIcon : item.icon,
                          size: 21,
                          color: isActive
                              ? AppColors.brand400
                              : AppColors.darkMuted,
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
