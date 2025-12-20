import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/service_controller.dart';
import 'service_detail_page.dart';

class AllServicesPage extends StatefulWidget {
  const AllServicesPage({super.key});

  @override
  State<AllServicesPage> createState() => _AllServicesPageState();
}

class _AllServicesPageState extends State<AllServicesPage> {
  final TextEditingController _searchController = TextEditingController();
  int? selectedIndex;

  @override
  void initState() {
    super.initState();
    // Set search controller text from controller
    final serviceController = Get.find<ServiceController>();
    _searchController.text = serviceController.searchQuery.value;

    // Listen to search controller changes
    _searchController.addListener(() {
      serviceController.searchServices(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Detect dark mode
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Color scheme
    final primaryColor = const Color(0xFF1E88E5);
    final backgroundColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: primaryColor,
        statusBarIconBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: true,
        onPopInvoked: (didPop) {
          if (didPop) return;
        },
        child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text(
            'Semua Layanan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: primaryColor,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: primaryColor,
            statusBarIconBrightness: Brightness.light,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              // Try multiple methods to ensure back navigation works
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                // Fallback to Get.back() if Navigator doesn't work
                Get.back();
              }
            },
          ),
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              margin: EdgeInsets.all(isLandscape ? 12 : 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    Icons.search_outlined,
                    color: Colors.grey.shade500,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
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
                        serviceController.searchServices('');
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
                    ),
                ],
              ),
            ),

            // Services Count
            Obx(() {
              final filteredCount = serviceController.filteredServices.length;
              final totalCount = serviceController.services.length;

              return Container(
                margin: EdgeInsets.symmetric(horizontal: isLandscape ? 12 : 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Text(
                      'Menampilkan $filteredCount dari $totalCount layanan',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Services Grid
            Expanded(
              child: Obx(() {
                final services = serviceController.filteredServices;

                if (serviceController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (services.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: isLandscape ? 60 : 80,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: isLandscape ? 12 : 16),
                        Text(
                          'Tidak ada layanan ditemukan',
                          style: TextStyle(
                            fontSize: isLandscape ? 14 : 18,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: isLandscape ? 6 : 8),
                        Text(
                          'Coba kata kunci pencarian lain',
                          style: TextStyle(
                            fontSize: isLandscape ? 11 : 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    isLandscape ? 12 : 16,
                    8,
                    isLandscape ? 12 : 16,
                    isLandscape ? 12 : 16,
                  ),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isLandscape ? 4 : 2,
                      childAspectRatio: isLandscape ? 0.95 : 1.1,
                      crossAxisSpacing: isLandscape ? 12 : 16,
                      mainAxisSpacing: isLandscape ? 12 : 16,
                    ),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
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
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    isSelected
                                        ? primaryColor.withOpacity(0.3)
                                        : Colors.black.withOpacity(0.08),
                                blurRadius: isSelected ? 20 : 12,
                                offset: Offset(0, isSelected ? 8 : 4),
                              ),
                            ],
                            border: Border.all(
                              color:
                                  isSelected
                                      ? primaryColor.withOpacity(0.5)
                                      : Colors.grey.shade200,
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
                                    color: service.getColor().withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Stack(
                                    children: [
                                      Center(
                                        child:
                                            service.imageUrl?.isNotEmpty == true
                                                ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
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
                                                            service.getColor(),
                                                      );
                                                    },
                                                    loadingBuilder: (
                                                      context,
                                                      child,
                                                      loadingProgress,
                                                    ) {
                                                      if (loadingProgress ==
                                                          null) {
                                                        return child;
                                                      }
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
                                                color: Colors.black.withOpacity(
                                                  0.1,
                                                ),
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
                                            service.description,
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
                                            padding: const EdgeInsets.symmetric(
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
                                                fontSize: isLandscape ? 10 : 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF43A047,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              Icons.arrow_forward_ios,
                                              color: const Color(0xFF43A047),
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
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
