import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../theme/app_colors.dart';

class SearchScreen extends StatefulWidget {
  final AppController controller;

  const SearchScreen({super.key, required this.controller});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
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
          appBar: AppBar(
            title: const Text('Tìm kiếm địa điểm'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  autofocus: true,
                  onChanged: (value) {
                    setState(() => query = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập tên tỉnh/thành phố...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: keyword.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() => query = '');
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: keyword.isEmpty
                      ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_city_outlined,
                          size: 42,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tìm kiếm tỉnh/thành phố',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Nhập tên tỉnh để xem kết quả',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                      : results.isEmpty
                      ? const Center(
                    child: Text(
                      'Không tìm thấy địa điểm phù hợp.',
                    ),
                  )
                      : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final province = results[index];

                      final added = widget.controller.savedIds
                          .contains(province.provinceId);

                      return ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.blue,
                        ),
                        title: Text(province.provinceName),
                        trailing: Icon(
                          added
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                          color: added ? Colors.green : AppColors.blue,
                        ),
                        onTap: () async {
                          await widget.controller.addProvince(
                            province.provinceId,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
