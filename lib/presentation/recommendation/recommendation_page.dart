import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';

import '../../api/wishlist/model/model_wishlist_all.dart';
import '../../constants/gaps.dart';
import '../../constants/sizes.dart';
import '../../routes/app_routes.dart';
import '../../shared/widget/app_textfield.dart';
import '../../shared/widget/book_card.dart';
import '../../shared/widget/book_card_skeleton.dart';
import '../../shared/widget/empty_list.dart';
import '../../theme/app_color.dart';
import '../../theme/app_text_stlye.dart';
import '../../utils/compute_luminance.dart';
import '../../utils/responsive_helper.dart';
import 'controller/recommendation_controller.dart';
import '../../utils/rent_price.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RecommendationController>();
    final theme = Theme.of(context);
    final crossAxisCount = ResponsiveHelper.getCrossAxisCount(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Rekomendasi Buku",
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.ts18Bold,
        ),
        actions: [
          IconButton(
            onPressed: controller.sort,
            icon: Icon(
              Icons.swap_vert_rounded,
              color: calculateLuminance(theme.primaryColor),
            ),
          ),
          HGap.s,
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.getMaxContentWidth(context),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.getHorizontalPadding(context),
            ),
            child: Column(
              children: [
                VGap.m,
                AppTextField(
                  type: TextFieldType.rounded,
                  controller: controller.searchController,
                  focusNode: controller.focusNode,
                  onTapOutside: (_) => controller.focusNode.unfocus(),
                  onChanged: controller.onSearch,
                  isError: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: Sizes.s, horizontal: Sizes.r),
                  suffix: GestureDetector(
                    onTap: () {
                      controller.onSearch("");
                      controller.searchController.clear();
                    },
                    child: const Icon(Icons.close_rounded),
                  ),
                  label: Text(
                    "Pencarian...",
                    style: AppTextStyle.ts18Reg.copyWith(color: AppColor.grey),
                  ),
                ),
                VGap.r,
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => await controller.onInit(),
                    child: SingleChildScrollView(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.only(bottom: Sizes.m),
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Obx(() {
                        final filteredBooks = controller.filteredBooks.value;
                        final _ = controller.asc.value; // Untuk trigger re-render
                        if (filteredBooks == null) {
                          return AlignedGridView.count(
                            shrinkWrap: true,
                            crossAxisCount: crossAxisCount,
                            itemCount: 10,
                            mainAxisSpacing: Sizes.r,
                            crossAxisSpacing: Sizes.r,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return const BookCardSkeleton();
                            },
                          );
                        }
                        if (controller.books.value?.isEmpty ?? true) {
                          return const Column(
                            children: [
                              VGap.m,
                              EmptyList(
                                description: "Tidak ada buku yang sedang direkomendasikan",
                              ),
                            ],
                          );
                        }
                        if (filteredBooks.isEmpty) {
                          return const Column(
                            children: [
                              VGap.m,
                              EmptyList(
                                description: "Buku yang Anda cari tidak ada",
                              ),
                            ],
                          );
                        }
                        return AlignedGridView.count(
                          shrinkWrap: true,
                          crossAxisCount: crossAxisCount,
                          itemCount: filteredBooks.length,
                          mainAxisSpacing: Sizes.r,
                          crossAxisSpacing: Sizes.r,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final payload = filteredBooks[index];
                            final buku = payload.buku;
                            return BookCard(
                              bukuPerpustakaan: BukuPerpustakaan.fromJson(payload.toJson()),
                              id: buku?.id ?? "-",
                              judul: buku?.judul ?? '-',
                              penulis: buku?.penulis ?? '-',
                              idSampul: buku?.assetSampulId,
                              copy: "${payload.jumlahSiapPinjam ?? '-'}",
                              harga: formatTokens(rentPriceInTokens(payload.buku?.hargaSewa, payload.buku?.promo)),
                              isPromo: isPromoActive(buku?.promo),
                              onTap: () => Get.toNamed(AppRoutes.book, arguments: payload),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                ),
                SafeArea(
                  child: Obx(() {
                    final isLoadedMore = controller.isLoadedMore.value;
                    if (isLoadedMore) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: Sizes.s),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  }),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
