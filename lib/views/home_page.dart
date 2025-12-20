import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/service_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/notification_controller.dart';
import 'service_detail_page.dart';
import 'all_services_page.dart';

class RepairServicePage extends StatefulWidget {
  const RepairServicePage({super.key});

  @override
  State<RepairServicePage> createState() => _RepairServicePageState();
}

class _RepairServicePageState extends State<RepairServicePage>
    with TickerProviderStateMixin {
  int? selectedIndex;
  double _itemSpacing = 15.0;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  bool _isPulsing = false;
  bool _isRotating = false;

  @override
  void initState() {
    super.initState();

    // Initialize search controller
    final serviceController = Get.find<ServiceController>();
    _searchController.addListener(() {
      serviceController.searchServices(_searchController.text);
    });

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _rotateAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  void _togglePulse() {
    setState(() {
      _isPulsing = !_isPulsing;
      if (_isPulsing) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    });
  }

  void _toggleRotate() {
    setState(() {
      _isRotating = !_isRotating;
      if (_isRotating) {
        _rotateController.repeat();
      } else {
        _rotateController.stop();
        _rotateController.reset();
      }
    });
  }

  // Helper method for bottom navigation items
  Widget _buildBottomNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isActive,
    required Color color,
    required Color unselectedColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? color : unselectedColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? color : unselectedColor,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final authController = Get.find<AuthController>();
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final mediaQuery = MediaQuery.of(context);

    // ✅ DETECT DARK MODE
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ✅ MODERN COLOR SCHEME - INSPIRED BY KLIKNCLEAN
    final primaryColor = const Color(0xFF1E88E5); // Modern blue
    final secondaryColor = const Color(0xFF00ACC1); // Teal accent
    final accentColor = const Color(0xFFFF6F00); // Orange for CTAs
    final successColor = const Color(0xFF43A047); // Green for success
    final appBarColor = isDark ? const Color(0xFF0D47A1) : primaryColor;
    final backgroundColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    final headerGradientStart = isDark ? const Color(0xFF1565C0) : primaryColor;
    final headerGradientEnd = isDark ? const Color(0xFF1976D2) : secondaryColor;
    final emptyStateColor =
        isDark ? const Color(0xFF90A4AE) : Colors.grey.shade600;
    final bottomNavBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final bottomNavSelected = primaryColor;
    final bottomNavUnselected =
        isDark ? const Color(0xFF90A4AE) : Colors.grey.shade500;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: appBarColor,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: bottomNavBg,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: appBarColor,
        extendBodyBehindAppBar: false,

        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.car_repair,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Corner Garage',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Layanan profesional',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          backgroundColor: appBarColor,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: appBarColor,
            statusBarIconBrightness: Brightness.light,
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: GetX<NotificationController>(
                init: Get.find<NotificationController>(),
                builder: (controller) => Stack(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                      onPressed: () => Get.toNamed('/notifications'),
                      tooltip: 'Notifikasi',
                    ),
                    if (controller.hasUnreadNotifications)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            controller.unreadCount > 99
                                ? '99+'
                                : '${controller.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: Icon(Icons.person_outline, color: Colors.white, size: 22),
                onPressed: () => Get.toNamed('/profile'),
                tooltip: 'Profil',
              ),
            ),
          ],
        ),

        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: backgroundColor,
          child: RefreshIndicator(
            onRefresh: () => serviceController.fetchAllServices(),
            color: isDark ? const Color(0xFF64B5F6) : null,
            backgroundColor: isDark ? const Color(0xFF263238) : null,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ✅ MODERN HEADER SECTION - KLIKNCLEAN STYLE
                SliverToBoxAdapter(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [headerGradientStart, headerGradientEnd],
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      isLandscape ? mediaQuery.padding.left + 20 : 24,
                      isLandscape ? 16 : 24,
                      isLandscape ? mediaQuery.padding.right + 20 : 24,
                      isLandscape ? 16 : 32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Welcome Section
                        Obx(() {
                          final user = authController.currentUser.value;
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: isLandscape ? 20 : 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Hai, ${user?.username ?? 'User'}! 👋',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: isLandscape ? 16 : 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Apa yang mau kita perbaiki hari ini?',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: isLandscape ? 12 : 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: successColor.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: isLandscape ? 16 : 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        SizedBox(height: isLandscape ? 20 : 28),

                        // Search Bar (Style KliknClean)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isSearching ? Icons.search : Icons.search_outlined,
                                color: _isSearching ? primaryColor : Colors.grey.shade500,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onTap: () {
                                    setState(() {
                                      _isSearching = true;
                                    });
                                  },
                                  onSubmitted: (value) {
                                    setState(() {
                                      _isSearching = false;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Cari layanan kendaraan...',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              if (_searchController.text.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    final serviceController = Get.find<ServiceController>();
                                    serviceController.clearSearch();
                                    setState(() {
                                      _isSearching = false;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.clear,
                                      color: Colors.grey.shade600,
                                      size: 18,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.tune,
                                    color: primaryColor,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        SizedBox(height: isLandscape ? 20 : 24),

                        // Service Categories
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Layanan Populer',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isLandscape ? 18 : 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.to(() => const AllServicesPage());
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Lihat Semua',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ✅ MODERN PROMOTION BANNER - KLIKNCLEAN STYLE
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(
                      isLandscape ? 12 : 20,
                      8,
                      isLandscape ? 12 : 20,
                      16,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accentColor, accentColor.withOpacity(0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'PROMO SPESIAL',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Diskon 20%',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'Untuk semua layanan',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Berlaku sampai 31 Desember',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.local_offer,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ✅ SERVICE GRID - ADAPTIVE
                Obx(() {
                  final services = _searchController.text.isNotEmpty
                      ? serviceController.filteredServices
                      : serviceController.services;

                  if (serviceController.isLoading.value) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (services.isEmpty) {
                    final isSearching = _searchController.text.isNotEmpty;
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isSearching ? Icons.search_off_rounded : Icons.inbox_outlined,
                              size: isLandscape ? 60 : 80,
                              color: emptyStateColor,
                            ),
                            SizedBox(height: isLandscape ? 12 : 16),
                            Text(
                              isSearching ? 'Tidak ada layanan ditemukan' : 'Belum ada layanan',
                              style: TextStyle(
                                fontSize: isLandscape ? 14 : 18,
                                color: emptyStateColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: isLandscape ? 6 : 8),
                            Text(
                              isSearching ? 'Coba kata kunci pencarian lain' : 'Tarik ke bawah untuk memuat ulang',
                              style: TextStyle(
                                fontSize: isLandscape ? 11 : 14,
                                color: emptyStateColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      isLandscape ? 12 : 20,
                      8,
                      isLandscape ? 12 : 20,
                      isLandscape ? 60 : 100,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isLandscape ? 4 : 2,
                        childAspectRatio: isLandscape ? 0.95 : 1.1,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final service = services[index];
                        final isSelected = selectedIndex == index;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedIndex = isSelected ? null : index;
                            });

                            if (!isSelected) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          ServiceDetailPage(service: service),
                                ),
                              );
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? const Color(0xFF1E1E1E)
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      isSelected
                                          ? primaryColor.withOpacity(0.3)
                                          : (isDark
                                              ? Colors.black26
                                              : Colors.black.withOpacity(0.08)),
                                  blurRadius: isSelected ? 20 : 12,
                                  offset: Offset(0, isSelected ? 8 : 4),
                                ),
                              ],
                              border: Border.all(
                                color:
                                    isSelected
                                        ? primaryColor.withOpacity(0.5)
                                        : (isDark
                                            ? const Color(0xFF2A2A2A)
                                            : Colors.grey.shade200),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Service Image/Icon Section
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: service.getColor().withOpacity(
                                        0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Stack(
                                      children: [
                                        Center(
                                          child:
                                              service.imageUrl != null &&
                                                      service
                                                          .imageUrl!
                                                          .isNotEmpty
                                                  ? ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    child: Image.network(
                                                      service.imageUrl!,
                                                      width: double.infinity,
                                                      height: double.infinity,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Icon(
                                                          service.getIcon(),
                                                          size:
                                                              isLandscape
                                                                  ? 24
                                                                  : 36,
                                                          color:
                                                              service
                                                                  .getColor(),
                                                        );
                                                      },
                                                      loadingBuilder: (
                                                        context,
                                                        child,
                                                        loadingProgress,
                                                      ) {
                                                        if (loadingProgress ==
                                                            null)
                                                          return child;
                                                        return Center(
                                                          child: SizedBox(
                                                            width:
                                                                isLandscape
                                                                    ? 20
                                                                    : 24,
                                                            height:
                                                                isLandscape
                                                                    ? 20
                                                                    : 24,
                                                            child: CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              valueColor:
                                                                  AlwaysStoppedAnimation<
                                                                    Color
                                                                  >(
                                                                    service
                                                                        .getColor(),
                                                                  ),
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  )
                                                  : Icon(
                                                    service.getIcon(),
                                                    size: isLandscape ? 32 : 48,
                                                    color: service.getColor(),
                                                  ),
                                        ),
                                        // Favorite Badge
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.1),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              Icons.favorite_border,
                                              color: Colors.grey.shade400,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Service Info Section
                                Expanded(
                                  flex: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      4,
                                      12,
                                      8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              service.name,
                                              style: TextStyle(
                                                color:
                                                    isDark
                                                        ? Colors.white
                                                        : Colors.grey.shade800,
                                                fontSize: isLandscape ? 12 : 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              service.description ?? '',
                                              style: TextStyle(
                                                color:
                                                    isDark
                                                        ? Colors.grey.shade400
                                                        : Colors.grey.shade600,
                                                fontSize: isLandscape ? 9 : 11,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: primaryColor.withOpacity(
                                                  0.1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                service.price,
                                                style: TextStyle(
                                                  color: primaryColor,
                                                  fontSize:
                                                      isLandscape ? 10 : 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: successColor.withOpacity(
                                                  0.1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Icon(
                                                Icons.arrow_forward_ios,
                                                color: successColor,
                                                size: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }, childCount: services.length),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),

        // ✅ MODERN BOTTOM NAVIGATION - KLIKNCLEAN STYLE
        bottomNavigationBar: Get.currentRoute == '/map' ? null : Container(
          decoration: BoxDecoration(
            color: bottomNavBg,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Home Button
                  _buildBottomNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: 'Home',
                    isActive: true,
                    color: bottomNavSelected,
                    unselectedColor: bottomNavUnselected,
                    onTap: () {},
                  ),
                  // Orders Button
                  _buildBottomNavItem(
                    icon: Icons.shopping_cart_outlined,
                    activeIcon: Icons.shopping_cart,
                    label: 'Pesanan',
                    isActive: false,
                    color: bottomNavSelected,
                    unselectedColor: bottomNavUnselected,
                    onTap: () => Get.offAllNamed('/orders'),
                  ),
                  // Map Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, secondaryColor],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      heroTag: 'map',
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      onPressed: () => Get.toNamed('/map'),
                      child: const Icon(
                        Icons.map_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  // Profile Button
                  _buildBottomNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profil',
                    isActive: false,
                    color: bottomNavSelected,
                    unselectedColor: bottomNavUnselected,
                    onTap: () => Get.toNamed('/profile'),
                  ),
                  // Settings Button
                  _buildBottomNavItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings,
                    label: 'Pengaturan',
                    isActive: false,
                    color: bottomNavSelected,
                    unselectedColor: bottomNavUnselected,
                    onTap: () => Get.offAllNamed('/settings'),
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
