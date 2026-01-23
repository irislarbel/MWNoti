import 'package:flutter/material.dart';
import 'package:mwnoti/template_models.dart'; // import 변경

class KakaoFeedPreview extends StatelessWidget {
  final TemplateConfig config; // 타입 변경

  const KakaoFeedPreview({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            '미리보기 (예상 디자인)',
            style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
        Container(
          width: 300,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildContent() {
    // 1. 텍스트 템플릿
    if (config is TextConfig) {
      final c = config as TextConfig;
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.text.isEmpty ? '메시지를 입력하세요' : c.text,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            const Divider(),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(child: Text(c.buttonTitle, style: const TextStyle(color: Colors.grey))),
            )
          ],
        ),
      );
    }

    // 2. FeedConfig (복잡한 레이아웃 별도 처리)
    if (config is FeedConfig) {
      return _buildFeedLayout(config as FeedConfig);
    }

    // 3. 나머지 (커머스, 위치) - 기존 심플 레이아웃 유지
    String imageUrl = '';
    String title = '';
    String desc = '';
    
    if (config is CommerceConfig) {
      imageUrl = (config as CommerceConfig).imageUrl;
      title = (config as CommerceConfig).title;
      desc = (config as CommerceConfig).description;
    } else if (config is LocationConfig) {
      imageUrl = (config as LocationConfig).imageUrl;
      title = (config as LocationConfig).title;
      desc = (config as LocationConfig).description;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: AspectRatio(
            aspectRatio: 1.91 / 1,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.broken_image, color: Colors.grey)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.isEmpty ? '제목' : title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text(desc.isEmpty ? '설명' : desc, style: TextStyle(fontSize: 13, color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
              
              if (config is CommerceConfig) ...[const SizedBox(height: 10), _buildPriceInfo(config as CommerceConfig)],
              if (config is LocationConfig) ...[
                const SizedBox(height: 10),
                Row(children: [const Icon(Icons.location_on, size: 14, color: Colors.grey), const SizedBox(width: 4), Expanded(child: Text((config as LocationConfig).address, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis))]),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Center(child: Text('자세히 보기', style: TextStyle(color: Colors.grey)))),
      ],
    );
  }

  // 피드 전용 레이아웃 빌더
  Widget _buildFeedLayout(FeedConfig c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2. 메인 이미지 (다시 최상단으로, 비율 1:1)
        if (c.contentImageUrl != null && c.contentImageUrl!.isNotEmpty)
          AspectRatio(
            aspectRatio: 1 / 1, 
            child: Image.network(
              c.contentImageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.broken_image, color: Colors.grey)),
            ),
          ),

        // 1. 프로필 영역 (이미지 아래로, 텍스트 로직 개선)
        if (c.itemContentProfileText != null && c.itemContentProfileText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                if (c.itemContentProfileImageUrl != null && c.itemContentProfileImageUrl!.isNotEmpty) ...[
                  CircleAvatar(
                    radius: 15,
                    backgroundImage: NetworkImage(c.itemContentProfileImageUrl!),
                    backgroundColor: Colors.grey[300],
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  c.itemContentProfileText!,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
                // 아이템 타이틀 (리스트 제목)
                if ((c.itemContentTitleImageText != null && c.itemContentTitleImageText!.isNotEmpty) ||
                    (c.itemContentTitleImageUrl != null && c.itemContentTitleImageUrl!.isNotEmpty) ||
                    (c.itemContentTitleImageCategory != null && c.itemContentTitleImageCategory!.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 2,
                      left: 10,
                      right: 10,
                      bottom: 3,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 왼쪽: 카테고리와 텍스트 그룹 (세로 배치)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (c.itemContentTitleImageText != null && c.itemContentTitleImageText!.isNotEmpty)
                              Text(
                                c.itemContentTitleImageText!,
                                style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13, color: Colors.black),
                              ),
                              if (c.itemContentTitleImageCategory != null && c.itemContentTitleImageCategory!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    c.itemContentTitleImageCategory!,
                                    style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 11, color: Color.fromRGBO(0, 0, 0, 0.4)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        
                        // 오른쪽: 이미지
                        if (c.itemContentTitleImageUrl != null && c.itemContentTitleImageUrl!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Image.network(
                            c.itemContentTitleImageUrl!,
                            width: 46, height: 46, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 20, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),        // 3. 본문 텍스트
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (c.contentTitle != null && c.contentTitle!.isNotEmpty)
                Text(c.contentTitle!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400)),
              
              if (c.contentDescription != null && c.contentDescription!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(c.contentDescription!, style: const TextStyle(fontSize: 11, color: Color.fromRGBO(0, 0, 0, 0.4))),
                ),

              // 3.5 아이템 리스트 (테이블 형태)
              if (c.itemContentItems != null && c.itemContentItems!.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),


                Column(
                  children: c.itemContentItems!.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.item, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          Text(item.itemOp, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              // 4. 아이템 리스트 요약 (피드 B형 느낌)
              if (c.itemContentSum != null && c.itemContentSum!.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(c.itemContentSum!, style: const TextStyle(fontSize: 13)),
                    if (c.itemContentSumOp != null)
                      Text(c.itemContentSumOp!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],

              // 5. 소셜 정보
              if (_hasSocialInfo(c)) ...[
                const SizedBox(height: 12),
                Text(
                  _buildSocialString(c),
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ],
          ),
        ),

        // 6. 버튼 영역
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(c.buttonTitle ?? '자세히 보기', style: const TextStyle(color: Colors.grey)),
              if (c.buttons1Title != null) ...[
                const SizedBox(width: 20),
                Container(width: 1, height: 12, color: Colors.grey[300]),
                const SizedBox(width: 20),
                Text(c.buttons1Title!, style: const TextStyle(color: Colors.grey)),
              ]
            ],
          ),
        ),
      ],
    );
  }

  bool _hasSocialInfo(FeedConfig c) {
    return c.socialLikeCount != null || c.socialCommentCount != null || c.socialSharedCount != null;
  }

  String _buildSocialString(FeedConfig c) {
    List<String> parts = [];
    if (c.socialLikeCount != null) parts.add('좋아요 ${c.socialLikeCount}');
    if (c.socialCommentCount != null) parts.add('댓글 ${c.socialCommentCount}');
    if (c.socialSharedCount != null) parts.add('공유 ${c.socialSharedCount}');
    return parts.join(' ∙ ');
  }

  Widget _buildPriceInfo(CommerceConfig c) {
    return Row(
      children: [
        if (c.discountPrice != null) ...[
          Text(
            '${c.discountPrice}원',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red),
          ),
          const SizedBox(width: 6),
          Text(
            '${c.regularPrice}원',
            style: const TextStyle(
              fontSize: 12, 
              color: Colors.grey, 
              decoration: TextDecoration.lineThrough
            ),
          ),
        ] else ...[
          Text('${c.regularPrice}원', style: const TextStyle(fontWeight: FontWeight.bold)),
        ]
      ],
    );
  }
}