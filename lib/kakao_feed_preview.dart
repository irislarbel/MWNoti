import 'package:flutter/material.dart';
import 'package:mwnoti/template_models.dart';
import 'package:mwnoti/app_styles.dart';

class KakaoFeedPreview extends StatelessWidget {
  final TemplateConfig config; // 타입 변경

  const KakaoFeedPreview({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 240,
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildContent(),
            ),
          ),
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
        // 2. 메인 이미지 (비율 제한: 2:1 ~ 3:4)
        if (c.contentImageUrl != null && c.contentImageUrl!.isNotEmpty)
          Builder(
            builder: (context) {
              double? targetRatio;
              // 1. 설정값이 있는 경우 비율 계산
              if (c.contentImageWidth != null && c.contentImageHeight != null && c.contentImageHeight! > 0) {
                 targetRatio = c.contentImageWidth! / c.contentImageHeight!;
              }

              // 2. 비율값 존재 시 Clamp (0.75 ~ 2.0) 후 적용
              if (targetRatio != null) {
                if (targetRatio > 2.0) targetRatio = 2.0;   // 2:1 (가로로 김)
                if (targetRatio < 0.75) targetRatio = 0.75; // 3:4 (세로로 김)
                
                return AspectRatio(
                  aspectRatio: targetRatio,
                  child: Image.network(
                    c.contentImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey[300], child: const Icon(Icons.broken_image, color: Colors.grey)),
                  ),
                );
              }
              
              // 3. 설정값 없을 때: 높이 제약으로 비율 제한 구현 (Width 300 고정 기준)
              // Min Ratio 3:4 => Max Height 400 (300 / 0.75)
              // Max Ratio 2:1 => Min Height 150 (300 / 2.0)
              return ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 150,
                  maxHeight: 400,
                ),
                child: Image.network(
                  c.contentImageUrl!,
                  width: double.infinity, // 부모(300)에 맞춤
                  fit: BoxFit.cover,      // 제약된 박스 내에서 꽉 차게(잘리더라도)
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              );
            },
          ),

        // 1. 프로필 영역 (이미지 아래로, 텍스트 로직 개선)
        if (c.itemContentProfileText != null && c.itemContentProfileText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 13, left: 10, right: 10),
            child: Row(
              children: [
                if (c.itemContentProfileImageUrl != null && c.itemContentProfileImageUrl!.isNotEmpty) ...[
                  CircleAvatar(
                    radius: 11.5,
                    backgroundImage: NetworkImage(c.itemContentProfileImageUrl!),
                    backgroundColor: Colors.grey[300],
                  ),
                  const SizedBox(width: 4),
                ],
                SizedBox(
                  width: 191,
                  child: Text(
                    c.itemContentProfileText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.applyTo(const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      height: 1.64,
                      letterSpacing: -0.3,
                      color: Color.fromRGBO(0, 0, 0, 0.85)
                    )),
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
                      top: 12,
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
                                SizedBox(
                                  width: 152,
                                  child: Text(
                                    c.itemContentTitleImageText!,
                                    maxLines: 2,
                                    overflow: TextOverflow.clip,
                                    style: AppStyles.applyTo(const TextStyle(fontWeight: FontWeight.w400, fontSize: 13, color: Colors.black, height: 1.31)),
                                  ),
                                ),
                              if (c.itemContentTitleImageCategory != null && c.itemContentTitleImageCategory!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: SizedBox(
                                    width: 152,
                                    child: Text(
                                      c.itemContentTitleImageCategory!,
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      style: AppStyles.applyTo(const TextStyle(fontWeight: FontWeight.w400, fontSize: 11, color: Color.fromRGBO(0, 0, 0, 0.4), height: 1.36)),
                                    ),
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
          padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 3.5 아이템 리스트 (테이블 형태)
              if (c.itemContentItems != null && c.itemContentItems!.isNotEmpty) ...[
                Column(
                  children: c.itemContentItems!.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 7),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 65,
                            child: Text(
                              item.item,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: AppStyles.applyTo(const TextStyle(fontSize: 13, color: Color.fromRGBO(0, 0, 0, 0.5), height: 1.31, letterSpacing: -0.3)),
                            ),
                          ),
                          SizedBox(
                            width: 92,
                            child: Text(
                              item.itemOp,
                              maxLines: 2,
                              overflow: TextOverflow.clip,
                              textAlign: TextAlign.right,
                              style: AppStyles.applyTo(const TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.black, height: 1.31,)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              // 4. 아이템 리스트 요약 (피드 B형 느낌)
              if (c.itemContentSum != null && c.itemContentSum!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 65,
                      child: Text(
                        c.itemContentSum!,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: AppStyles.applyTo(const TextStyle(fontSize: 13, color: Color.fromRGBO(0, 0, 0, 0.5), height: 1.31, letterSpacing: -0.3)),
                      ),
                    ),
                    if (c.itemContentSumOp != null)
                      SizedBox(
                        width: 92,
                        child: Text(
                          c.itemContentSumOp!,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          textAlign: TextAlign.right,
                          style: AppStyles.applyTo(const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Colors.black, height: 1.13)),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 11),
              if (c.contentTitle != null && c.contentTitle!.isNotEmpty)
                SizedBox(
                  width: 218,
                  child: Text(
                    c.contentTitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.applyTo(const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color.fromRGBO(17, 17, 17, 1), height: 1.21)),
                  ),
                ),

              if (c.contentDescription != null && c.contentDescription!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(
                    width: 218,
                    child: Text(
                      c.contentDescription!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.applyTo(const TextStyle(fontSize: 13, color: Color.fromRGBO(0, 0, 0, 0.5), letterSpacing: -0.3, height: 1.31)),
                    ),
                  ),
                ),



              // 5. 소셜 정보 (우선순위 상위 3개 노출)
              if (_hasSocialInfo(c)) ...[
                const SizedBox(height: 12),
                _buildSocialRow(c),
              ],
            ],
          ),
        ),

        // 6. 버튼 영역
        Padding(
          padding: const EdgeInsets.only(top: 8, left: 10, right: 10),
          child: Builder(
            builder: (context) {
              // === [설정] 버튼 스타일 수정하는 곳 ===
              const double btnHeight = 36.0;            // 버튼 높이
              const double btnWidth = 106.5;            // 버튼 너비 (두 버튼일 때 유용)
              const double btnSpacing = 5.0;            // 버튼 사이 간격
              const Color btnColor = Color.fromRGBO(241, 242, 244, 1); // 버튼 배경색
              const double btnRadius = 4.0;             // 버튼 모서리 둥글기
              // ===================================

              final b1 = c.buttons1Title;
              final b2 = c.buttons2Title;
              final hasB1 = b1 != null && b1.isNotEmpty;
              final hasB2 = b2 != null && b2.isNotEmpty;

              // 공통 버튼 위젯 빌더
              Widget buildSingleButton(String t, {double? width}) => Container(
                height: btnHeight,
                width: width ?? double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: btnColor, borderRadius: BorderRadius.circular(btnRadius)),
                child: SizedBox(
                  width: (width ?? 280) - 8,
                  child: Text(
                    t,
                    style: AppStyles.applyTo(const TextStyle(color: Colors.black, fontSize: 13, height: 2.77)),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    textAlign: TextAlign.center,
                  ),
                ),
              );

              // 1. 둘 다 없는 경우
              if (!hasB1 && !hasB2) {
                 return Center(child: buildSingleButton('자세히 보기', width: btnWidth));
              }

              // 2. 둘 다 있는 경우 (간격 둠, 고정 너비)
              if (hasB1 && hasB2) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildSingleButton(b1!, width: btnWidth),
                    const SizedBox(width: btnSpacing),
                    buildSingleButton(b2!, width: btnWidth),
                  ],
                );
              }

              // 3. 하나만 있는 경우
              return Center(child: buildSingleButton(hasB1 ? b1! : b2!));
            }
          ),
        ),


        // 7. 출처 (앱 정보) 영역
        Padding(
          padding: const EdgeInsets.only(top: 7, bottom: 11, left: 10, right: 9), // 세로 여백 축소
          child: Row(
            children: [
              const Icon(Icons.local_cafe, size: 13, color: Colors.grey),
               const SizedBox(width: 4),
               Text('오늘의 디저트', style: AppStyles.applyTo(const TextStyle(color: Color.fromRGBO(0, 0, 0, 0.4), fontSize: 12, height: 1.25))),
               const Spacer(),
              Text('설정', style: AppStyles.applyTo(const TextStyle(color: Color.fromRGBO(0, 0, 0, 0.4), fontSize: 12, height: 1.25))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialRow(FeedConfig c) {
    // 우선순위대로 리스트 생성
    final allItems = [
      if (c.socialLikeCount != null) _SocialItem(Icons.favorite_border, c.socialLikeCount!),
      if (c.socialCommentCount != null) _SocialItem(Icons.chat_bubble_outline, c.socialCommentCount!),
      if (c.socialSharedCount != null) _SocialItem(Icons.share, c.socialSharedCount!),
      if (c.socialViewCount != null) _SocialItem(Icons.visibility_outlined, c.socialViewCount!),
      if (c.socialSubscriberCount != null) _SocialItem(Icons.person_add_alt_1, c.socialSubscriberCount!),
    ];

    // 상위 3개만 선택
    final displayItems = allItems.take(3).toList();

    return Row(
      children: displayItems.map((item) {
        return Row(
          children: [
            // 아이콘 비율 강제 조정 (SizedBox 크기에 맞춰 뭉개짐)
            SizedBox(
              width: 15,
              height: 13,
              child: FittedBox(
                fit: BoxFit.fill,
                child: Icon(item.icon, color: Colors.grey),
              ),
            ),
            Text('${item.count}', style: AppStyles.applyTo(const TextStyle(fontSize: 13, color: Color.fromRGBO(0, 0, 0, 0.4)))),
            if (item != displayItems.last) const SizedBox(width: 10), // 마지막 아이템이 아니면 간격 추가
          ],
        );
      }).toList(),
    );
  }

  bool _hasSocialInfo(FeedConfig c) {
    return c.socialLikeCount != null || 
           c.socialCommentCount != null || 
           c.socialSharedCount != null ||
           c.socialViewCount != null ||
           c.socialSubscriberCount != null;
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

class _SocialItem {
  final IconData icon;
  final int count;
  _SocialItem(this.icon, this.count);
}