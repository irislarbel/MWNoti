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
    // 1. 텍스트 템플릿 (구조가 완전 다름)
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

    // 2. 나머지 (피드, 커머스, 위치) - 이미지+제목+설명 공통 구조
    String imageUrl = '';
    String title = '';
    String desc = '';
    
    if (config is FeedConfig) {
      imageUrl = (config as FeedConfig).contentImageUrl ?? '';
      title = (config as FeedConfig).contentTitle ?? '';
      desc = (config as FeedConfig).contentDescription ?? '';
    } else if (config is CommerceConfig) {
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
        // 상단 이미지
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: AspectRatio(
            aspectRatio: 1.91 / 1,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
        ),

        // 텍스트 내용
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.isEmpty ? '제목' : title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                desc.isEmpty ? '설명' : desc,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              // 추가 정보 (가격 or 주소)
              if (config is CommerceConfig) ...[
                const SizedBox(height: 10),
                _buildPriceInfo(config as CommerceConfig),
              ],
              if (config is LocationConfig) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        (config as LocationConfig).address,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: Text('자세히 보기', style: TextStyle(color: Colors.grey))),
        ),
      ],
    );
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