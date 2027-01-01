import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../theme/app_colors.dart';

class SearchScreen extends StatefulWidget {
  final AppController controller;

  const SearchScreen({
    super.key,
    required this.controller,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final keyword = query.trim().toLowerCase();

        final results = keyword.isEmpty
            ? []
            : widget.controller.provinces.where((province) {
          return province.provinceName
              .toLowerCase()
              .contains(keyword);
        }).toList();

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text(
              'Tìm kiếm địa điểm',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            centerTitle: false,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colorScheme.outlineVariant,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      autofocus: false,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 14,
                      ),
                      onChanged: (value) {
                        setState(() {
                          query = value;
                        });
                      },
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Nhập tên tỉnh/thành phố...',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colorScheme.primary,
                          size: 23,
                        ),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                          onPressed: _clearSearch,
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 17),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  if (keyword.isNotEmpty && results.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Kết quả tìm kiếm (${results.length})',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                  Expanded(
                    child: keyword.isEmpty
                        ? _buildEmptyState(
                      context: context,
                      icon: Icons.location_city_outlined,
                      title: 'Tìm kiếm tỉnh/thành phố',
                      subtitle:
                      'Nhập tên địa điểm để xem thông tin thời tiết',
                    )
                        : results.isEmpty
                        ? _buildEmptyState(
                      context: context,
                      icon: Icons.search_off_rounded,
                      title: 'Không tìm thấy địa điểm',
                      subtitle:
                      'Thử kiểm tra lại từ khóa tìm kiếm nhé',
                    )
                        : ListView.separated(
                      keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final province = results[index];

                        final added = widget.controller.savedIds
                            .contains(province.provinceId);

                        return Material(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              await widget.controller.addProvince(
                                province.provinceId,
                              );

                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(16),
                                border: Border.all(
                                  color:
                                  colorScheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary
                                          .withValues(alpha: 0.10),
                                      borderRadius:
                                      BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      Icons.location_on_outlined,
                                      color: colorScheme.primary,
                                      size: 23,
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          province.provinceName,
                                          style: theme
                                              .textTheme.bodyLarge
                                              ?.copyWith(
                                            color:
                                            colorScheme.onSurface,
                                            fontWeight:
                                            FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Tỉnh / Thành phố',
                                          style: theme
                                              .textTheme.bodySmall
                                              ?.copyWith(
                                            color: colorScheme
                                                .onSurfaceVariant,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    added
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline,
                                    color: added
                                        ? Colors.green
                                        : colorScheme.primary,
                                    size: 23,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              icon,
              size: 35,
              color: colorScheme.primary.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
