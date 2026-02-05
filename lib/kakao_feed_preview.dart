import 'package:flutter/material.dart';
import 'package:mwnoti/template_models.dart';
import 'package:mwnoti/app_styles.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';

enum SectionType {
  profile, itemTitle, mainImage, title, description, itemListItem, itemSum, social, button1, button2, commercePrice, locationAddress,
}
enum ActionType { add, edit, delete }

class KakaoFeedPreview extends StatefulWidget {
  final TemplateConfig config;
  final Function(SectionType type, ActionType action, {int? index})? onAction;
  const KakaoFeedPreview({super.key, required this.config, this.onAction});
  @override State<KakaoFeedPreview> createState() => _KakaoFeedPreviewState();
}

class _KakaoFeedPreviewState extends State<KakaoFeedPreview> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 460, 
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // 1. 배경 흰색 박스 (중앙 260px 영역)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 100),
              child: Container(
                width: 260,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 4))],
                ),
                constraints: const BoxConstraints(minHeight: 100),
              ),
            ),
            // 2. 실제 콘텐츠 및 버튼 영역 (전체 460px 사용)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInteractiveContent(),
                // 하단 출처 (중앙 260px 내부에 배치)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 10),
                  child: SizedBox(
                    width: 260,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(children: [
                        const Icon(Icons.local_cafe, size: 13, color: Colors.grey), 
                        const SizedBox(width: 4), 
                        Text('앱 이름', style: TextStyle(color: Colors.grey, fontSize: 11))
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveContent() {
    final c = widget.config;
    if (c is TextConfig) {
      return _buildSectionWrapper(
        type: SectionType.title,
        hasData: c.text.isNotEmpty,
        contentBuilder: () => Padding(padding: const EdgeInsets.all(20.0), child: Text(c.text.isEmpty ? '메시지 내용' : c.text)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c is FeedConfig) ...[
          _buildSectionWrapper(
            type: SectionType.profile,
            hasData: c.itemContentProfileText != null && c.itemContentProfileText!.isNotEmpty,
            placeholderLabel: '프로필',
            contentBuilder: () => Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                if (c.itemContentProfileImageUrl != null && c.itemContentProfileImageUrl!.isNotEmpty) ...[
                  CircleAvatar(backgroundImage: NetworkImage(c.itemContentProfileImageUrl!), radius: 11), 
                  const SizedBox(width: 5)
                ],
                Expanded(child: Text(c.itemContentProfileText ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ]),
            ),
          ),
          _buildSectionWrapper(
            type: SectionType.itemTitle,
            hasData: c.itemContentTitleImageText != null && c.itemContentTitleImageText!.isNotEmpty,
            placeholderLabel: '상단 타이틀',
            contentBuilder: () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(children: [
                Expanded(child: Text(c.itemContentTitleImageText ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis)),
                if (c.itemContentTitleImageUrl != null && c.itemContentTitleImageUrl!.isNotEmpty) 
                  SizedBox(
                    width: 40, height: 40,
                    child: Image.network(c.itemContentTitleImageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 20)),
                  ),
              ]),
            ),
          ),
        ],

        _buildSectionWrapper(
          type: SectionType.mainImage,
          hasData: _hasImageData(c),
          placeholderLabel: '이미지',
          contentBuilder: () => _buildMainImage(c),
        ),

        if (c is FeedConfig) ...[
          if (c.itemContentItems != null)
            ...c.itemContentItems!.asMap().entries.map((entry) => _buildSectionWrapper(
              type: SectionType.itemListItem,
              index: entry.key,
              hasData: true,
              contentBuilder: () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(entry.value.item ?? '', style: const TextStyle(fontSize: 13, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  Text(entry.value.itemOp ?? '', style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            )),
          
          if ((c.itemContentItems?.length ?? 0) < 3)
            _buildSectionWrapper(
              type: SectionType.itemListItem, 
              hasData: false, 
              placeholderLabel: '리스트 항목', 
              contentBuilder: () => const SizedBox.shrink()
            ),
        ],

        if (c is FeedConfig)
          _buildSectionWrapper(
            type: SectionType.itemSum,
            hasData: c.itemContentSum != null,
            placeholderLabel: '합계/요약',
            contentBuilder: () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Text(c.itemContentSum ?? '', style: const TextStyle(fontSize: 13, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text(c.itemContentSumOp ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ),

        _buildSectionWrapper(
          type: SectionType.title,
          hasData: _getTitle(c).isNotEmpty,
          placeholderLabel: '제목',
          contentBuilder: () => Padding(padding: const EdgeInsets.only(left: 12, right: 12, top: 10), child: Text(_getTitle(c), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ),

        _buildSectionWrapper(
          type: SectionType.description,
          hasData: _getDesc(c).isNotEmpty,
          placeholderLabel: '설명',
          contentBuilder: () => Padding(padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 8), child: Text(_getDesc(c), style: const TextStyle(fontSize: 13, color: Colors.grey), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ),

        if (c is CommerceConfig)
          _buildSectionWrapper(type: SectionType.commercePrice, hasData: true, contentBuilder: () => Padding(padding: const EdgeInsets.all(12), child: _buildPriceInfo(c))),
        if (c is LocationConfig)
          _buildSectionWrapper(type: SectionType.locationAddress, hasData: true, contentBuilder: () => Padding(padding: const EdgeInsets.all(12), child: Text(c.address, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis))),

        if (c is FeedConfig)
          _buildSectionWrapper(
            type: SectionType.social,
            hasData: _hasSocialData(c),
            placeholderLabel: '소셜 정보',
            contentBuilder: () => Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: _buildSocialRow(c)),
          ),

        _buildButtonsRow(c),
      ],
    );
  }

  Widget _buildButtonsRow(TemplateConfig c) {
    String? b1; String? b2;
    if (c is FeedConfig) { b1 = c.buttons1Title; b2 = c.buttons2Title; } else { b1 = '자세히 보기'; }
    return Row(
      children: [
        const SizedBox(width: 100),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Expanded(child: _buildSectionWrapper(type: SectionType.button1, hasData: b1 != null, placeholderLabel: '버튼 1', contentBuilder: () => _buildSingleButton(b1 ?? '버튼 1'), isInsideButtonRow: true)),
                if (c is FeedConfig) ...[
                  const SizedBox(width: 6), 
                  Expanded(child: _buildSectionWrapper(type: SectionType.button2, hasData: b2 != null, placeholderLabel: '버튼 2', contentBuilder: () => _buildSingleButton(b2 ?? '버튼 2'), isInsideButtonRow: true))
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 100),
      ],
    );
  }

  Widget _buildSingleButton(String label) => Container(height: 35, decoration: BoxDecoration(color: const Color(0xFFF1F2F4), borderRadius: BorderRadius.circular(4)), alignment: Alignment.center, child: Text(label, style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis));

  bool _hasImageData(TemplateConfig c) {
    if (c is FeedConfig) return c.contentImageUrl != null && c.contentImageUrl!.isNotEmpty;
    if (c is CommerceConfig) return c.imageUrl.isNotEmpty;
    if (c is LocationConfig) return c.imageUrl.isNotEmpty;
    return false;
  }
  String _getTitle(TemplateConfig c) => (c is FeedConfig) ? (c.contentTitle ?? '') : (c is CommerceConfig ? c.title : (c is LocationConfig ? c.title : ''));
  String _getDesc(TemplateConfig c) => (c is FeedConfig) ? (c.contentDescription ?? '') : (c is CommerceConfig ? c.description : (c is LocationConfig ? c.description : ''));
  bool _hasSocialData(FeedConfig c) => c.socialLikeCount != null || c.socialCommentCount != null || c.socialSharedCount != null;

  Widget _buildMainImage(TemplateConfig c) {
    String url = (c is FeedConfig) ? (c.contentImageUrl ?? '') : (c is CommerceConfig ? c.imageUrl : (c is LocationConfig ? c.imageUrl : ''));
    if (url.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: AspectRatio(aspectRatio: 1.91 / 1, child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey[100]))),
    );
  }

  Widget _buildPriceInfo(CommerceConfig c) => Row(children: [
    if (c.discountPrice != null) ...[
      Text('${c.discountPrice}원', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)), 
      const SizedBox(width: 5), 
      Text('${c.regularPrice}원', style: const TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.lineThrough))
    ] else 
      Text('${c.regularPrice}원', style: const TextStyle(fontWeight: FontWeight.bold))
  ]);

  Widget _buildSocialRow(FeedConfig c) => Row(children: [
    if (c.socialLikeCount != null) _socialItem(Icons.favorite_border, c.socialLikeCount!),
    if (c.socialCommentCount != null) _socialItem(Icons.chat_bubble_outline, c.socialCommentCount!),
    if (c.socialSharedCount != null) _socialItem(Icons.share, c.socialSharedCount!),
  ]);
  Widget _socialItem(IconData icon, int count) => Row(children: [Icon(icon, size: 12, color: Colors.grey), const SizedBox(width: 2), Text('$count', style: const TextStyle(fontSize: 11, color: Colors.grey)), const SizedBox(width: 8)]);

  Widget _buildSectionWrapper({required SectionType type, int? index, required bool hasData, required Widget Function() contentBuilder, String? placeholderLabel, bool isInsideButtonRow = false}) {
    return _SectionInteractionManager(
      type: type, index: index, hasData: hasData, placeholderLabel: placeholderLabel ?? '',
      onAction: widget.onAction,
      isInsideButtonRow: isInsideButtonRow,
      child: hasData ? contentBuilder() : const SizedBox.shrink(),
    );
  }
}

class _SectionInteractionManager extends StatefulWidget {
  final SectionType type;
  final int? index;
  final bool hasData;
  final String placeholderLabel;
  final Widget child;
  final bool isInsideButtonRow;
  final Function(SectionType, ActionType, {int? index})? onAction;
  const _SectionInteractionManager({required this.type, this.index, required this.hasData, required this.placeholderLabel, required this.child, this.onAction, this.isInsideButtonRow = false});
  @override State<_SectionInteractionManager> createState() => _SectionInteractionManagerState();
}

class _SectionInteractionManagerState extends State<_SectionInteractionManager> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    final content = GestureDetector(
      onTapUp: (_) => widget.hasData ? widget.onAction?.call(widget.type, ActionType.edit, index: widget.index) : null,
      child: Container(
        constraints: BoxConstraints(minHeight: widget.hasData ? 0 : 15),
        decoration: BoxDecoration(
          border: Border.all(color: _isHovered && widget.hasData ? Colors.blue : Colors.transparent, width: 1.5),
          color: !widget.hasData && _isHovered ? Colors.blue.withOpacity(0.05) : Colors.transparent,
        ),
        child: widget.child,
      ),
    );

    if (widget.isInsideButtonRow) {
      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: content,
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: widget.hasData 
              ? Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  IconButton(onPressed: () => widget.onAction?.call(widget.type, ActionType.delete, index: widget.index), icon: const Icon(Icons.remove_circle, color: Colors.red, size: 20), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                  Container(width: 8, height: 1, color: Colors.red.withOpacity(0.3)),
                ])
              : null,
          ),
          Container(width: 260, constraints: const BoxConstraints(maxWidth: 260), child: content),
          SizedBox(
            width: 100,
            child: !widget.hasData
              ? Row(children: [
                  Container(width: 8, height: 1, color: Colors.blue.withOpacity(0.3)),
                  ElevatedButton(onPressed: () => widget.onAction?.call(widget.type, ActionType.add, index: widget.index), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 4), elevation: 2, minimumSize: const Size(0, 24), textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), child: Text('${widget.placeholderLabel} +')),
                ])
              : null,
          ),
        ],
      ),
    );
  }
}
