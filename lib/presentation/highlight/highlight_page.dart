import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';

import '../../api/api_path.dart';
import '../../api/wishlist/model/model_wishlist_all.dart';
import '../../constants/gaps.dart';
import '../../constants/sizes.dart';
import '../../routes/app_routes.dart';
import '../../shared/widget/book_card.dart';
import '../../shared/widget/empty_list.dart';
import '../../theme/app_text_stlye.dart';
import '../../utils/responsive_helper.dart';
import '../index/controller/index_controller.dart';
import '../../utils/rent_price.dart';

class HighlightPage extends StatelessWidget {
  const HighlightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<IndexController>();
    final size = MediaQuery.of(context).size;
    final crossAxisCount = ResponsiveHelper.getCrossAxisCount(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );
    final bannerHeight = ResponsiveHelper.responsive<double>(
      context,
      mobile: 150,
      tablet: 200,
      desktop: 250,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sorotan"),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper.getMaxContentWidth(context),
            ),
            child: RefreshIndicator(
              onRefresh: controller.onInit,
              child: Obx(() {
                final banners = controller.banners.value;
                final promoBooks = controller.promoBooks.value;
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.getHorizontalPadding(context),
                        ),
                        controller: controller.scrollController,
                        shrinkWrap: true,
                        children: [
                      VGap.m,
                      for (var banner in banners) ...[
                        InkWell(
                          onTap: () => controller.showLargeBanner(banners, banners.indexOf(banner)),
                          borderRadius: const BorderRadius.all(Radius.circular(Sizes.s)),
                          child: Container(
                            height: bannerHeight,
                            width: size.width,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(APIPath.publicAsset(banner)),
                                fit: BoxFit.cover,
                              ),
                              borderRadius: const BorderRadius.all(Radius.circular(Sizes.s)),
                            ),
                          ),
                        ),
                        VGap.r,
                      ],
                      VGap.r,
                      Text(
                        "Buku yang sedang promo",
                        style: AppTextStyle.ts14Bold,
                      ),
                      VGap.r,
                      if (promoBooks?.isNotEmpty ?? false) ...[
                        AlignedGridView.count(
                          shrinkWrap: true,
                          crossAxisCount: crossAxisCount,
                          itemCount: promoBooks?.length,
                          mainAxisSpacing: Sizes.r,
                          crossAxisSpacing: Sizes.r,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final payload = promoBooks![index];
                            final book = payload.buku;
                            return BookCard(
                              bukuPerpustakaan: BukuPerpustakaan.fromJson(payload.toJson()),
                              id: book?.id ?? "-",
                              judul: book?.judul ?? "-",
                              penulis: book?.penulis ?? "-",
                              idSampul: book?.assetSampulId,
                              copy: "${payload.jumlahSiapPinjam ?? '-'}",
                              harga: formatTokens(rentPriceInTokens(payload.buku?.hargaSewa, payload.buku?.promo)),
                              isPromo: isPromoActive(payload.buku?.promo),
                              onTap: () => Get.toNamed(AppRoutes.book, arguments: payload),
                            );
                          },
                        ),
                      ] else ...[
                        const EmptyList(description: "Tidak ada buku yang sedang promo")
                      ],
                      VGap.m,
                    ],
                  ),
                ),
                SafeArea(
                  child: Obx(() {
                    final isLoadedMore = controller.isLoadedMore.value;
                    if (isLoadedMore) {
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    } else {
                      return const SizedBox();
                    }
                  }),
                )
              ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
