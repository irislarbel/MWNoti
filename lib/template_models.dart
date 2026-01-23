import 'dart:convert';

import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';


abstract class TemplateConfig {
  final String type; // FEED, LIST, COMMERCE, LOCATION, TEXT, CALENDAR

  TemplateConfig(this.type);

  Map<String, dynamic> toJson();

  // 팩토리 메서드: JSON의 'type'를 보고 자식 객체를 생성. FEED는 디폴트로 넘김
  factory TemplateConfig.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'FEED';
    switch (type) {
      case 'LIST':
        return CommerceConfig.fromJson(json);
      case 'COMMERCE':
        return CommerceConfig.fromJson(json);
      case 'LOCATION':
        return LocationConfig.fromJson(json);
      case 'TEXT':
        return TextConfig.fromJson(json);
      case 'CALENDAR':
        return TextConfig.fromJson(json);
      case 'FEED':
      default:
        return FeedConfig.fromJson(json);
    }
  }

  static TemplateConfig fromRawJson(String str) => TemplateConfig.fromJson(json.decode(str));
  String toRawJson() => json.encode(toJson());


  // 프리셋별 데이터 기본값

  static List<TemplateConfig> presets = [
    // 1. 기본 피드
    FeedConfig(
      contentTitle: '개인 텀블러 사용으로 환경보호에 동참해 주세요! 음료 가격을 할인해 드립니다.',
      contentDescription: '텀블러에 음료를 담아 가실 경우, 500원을 할인해 드립니다. 텀블러 증정 여름 한정 메뉴도 만나보세요.',
      contentImageUrl: 'https://picsum.photos/id/1/600/600',
      contentImageWidth: 600,
      contentImageHeight: 600,
      contentLinkWebUrl: 'https://naver.com',
      contentLinkMobileWebUrl: 'https://naver.com',
      itemContentProfileText: '주문해 주셔서 감사합니다.',
      itemContentProfileImageUrl: 'https://picsum.photos/id/2/600/600',
      itemContentTitleImageText: '[신제품] 브라우니',
      itemContentTitleImageUrl: 'https://picsum.photos/id/3/600/600',
      itemContentTitleImageCategory: '디저트',
      itemContentItems: [
        ItemInfo(item: '데이터1', itemOp: '설명1'),
        ItemInfo(item: '데이터2', itemOp: '설명2'),
        ItemInfo(item: '데이터3', itemOp: '설명3'),
        ItemInfo(item: '데이터4', itemOp: '설명4'),
        ItemInfo(item: '데이터5', itemOp: '설명5')],
      itemContentSum: '요약?정리?',
      itemContentSumOp: 'ㅇㅇ',
      socialLikeCount: 1,
      socialCommentCount: 2,
      socialSharedCount: 3,
      socialViewCount: 4,
      socialSubscriberCount: 5,
      buttonTitle: '',
      buttons1Title: '버튼1(없애기가능)',
      buttons1LinkWebUrl: 'https://youtube.com',
      buttons1LinkMobileWebUrl: 'https://youtube.com',
      buttons2Title: '버튼2(이거도)',
      buttons2LinkWebUrl: 'https://youtube.com',
      buttons2LinkMobileWebUrl: 'https://youtube.com',
    ),
    // 2. 쇼핑 (가격 포함)
    CommerceConfig(
      title: '여름 초특가 세일',
      description: '선착순 100명 한정!',
      imageUrl: 'https://picsum.photos/id/20/600/600',
      webUrl: 'https://developers.kakao.com',
      regularPrice: 50000,
      discountPrice: 29900,
    ),
    // 3. 위치 (주소 포함)
    LocationConfig(
      title: '지점 안내',
      description: '강남역 10번 출구 도보 3분',
      imageUrl: 'https://picsum.photos/id/10/600/300',
      webUrl: 'https://map.kakao.com',
      address: '서울시 강남구 테헤란로 123',
    ),
    // 4. 텍스트 (이미지 없음, 심플)
    TextConfig(
      text: '안녕하세요! 카카오톡 공유 기능 테스트 중입니다. 링크를 클릭해보세요.',
      webUrl: 'https://developers.kakao.com',
      buttonTitle: '지금 확인하기',
    ),
  ];
}

// 타입별 클래스 https://developers.kakao.com/docs/latest/ko/message-template/default << 객체별 설명 문서

// [FEED] 피드형
class FeedConfig extends TemplateConfig {

  // content 메시지의 메인 콘텐츠 정보
  String? contentTitle;
  String? contentImageUrl;
  int? contentImageWidth;
  int? contentImageHeight;
  String? contentDescription;
  Link? contentLink;

  // contentLink 데이터
  String? contentLinkWebUrl;
  String? contentLinkMobileWebUrl;

  // itemContent
  String? itemContentProfileText;
  String? itemContentProfileImageUrl;
  String? itemContentTitleImageText;
  String? itemContentTitleImageUrl;
  String? itemContentTitleImageCategory;
  List<ItemInfo>? itemContentItems;
  String? itemContentSum;
  String? itemContentSumOp;

  // social
  int? socialLikeCount;
  int? socialCommentCount;
  int? socialSharedCount;
  int? socialViewCount;
  int? socialSubscriberCount;

  // buttonTitle
  String? buttonTitle;

  // buttons1
  String? buttons1Title;
  Link? buttons1Link;

  // buttons1Link 데이터
  String? buttons1LinkWebUrl;
  String? buttons1LinkMobileWebUrl;

  // buttons2
  String? buttons2Title;
  Link? buttons2Link;

  // buttons2Link 데이터
  String? buttons2LinkWebUrl;
  String? buttons2LinkMobileWebUrl;

  FeedConfig({
    this.contentTitle,
    this.contentImageUrl,
    this.contentImageWidth,
    this.contentImageHeight,
    this.contentDescription,
    this.contentLink,
    this.contentLinkWebUrl,
    this.contentLinkMobileWebUrl,
    this.itemContentProfileText,
    this.itemContentProfileImageUrl,
    this.itemContentTitleImageText,
    this.itemContentTitleImageUrl,
    this.itemContentTitleImageCategory,
    this.itemContentItems,
    this.itemContentSum,
    this.itemContentSumOp,
    this.socialLikeCount,
    this.socialCommentCount,
    this.socialSharedCount,
    this.socialViewCount,
    this.socialSubscriberCount,
    this.buttonTitle,
    this.buttons1Title,
    this.buttons1Link,
    this.buttons1LinkWebUrl,
    this.buttons1LinkMobileWebUrl,
    this.buttons2Title,
    this.buttons2Link,
    this.buttons2LinkWebUrl,
    this.buttons2LinkMobileWebUrl,
  }) : super('FEED');

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'content': {
      'title': contentTitle,
      'imageUrl': contentImageUrl,
      'imageWidth': contentImageWidth,
      'imageHeight': contentImageHeight,
      'description': contentDescription,
      'link': {
        'webUrl': contentLinkWebUrl,
        'mobileWebUrl': contentLinkMobileWebUrl,
      },
    },
    'itemContent': {
      'profileText': itemContentProfileText,
      'profileImageUrl': itemContentProfileImageUrl,
      'titleImageText': itemContentTitleImageText,
      'titleImageUrl': itemContentTitleImageUrl,
      'titleImageCategory': itemContentTitleImageCategory,
      'items': itemContentItems,
      'sum': itemContentSum,
      'sumOp': itemContentSumOp,
    },
    'social': {
      'likeCount': socialLikeCount,
      'commentCount': socialCommentCount,
      'sharedCount': socialSharedCount,
      'viewCount': socialViewCount,
      'subscriberCount': socialSubscriberCount,
    },
    'buttonTitle': {
      'buttonTitle': buttonTitle
    },
    'buttons': {
      'button1': {
        'title': buttons1Title,
        'link': {
          'webUrl': buttons1LinkWebUrl,
          'mobileWebUrl': buttons1LinkMobileWebUrl,
        }
      },
      'button2': {
        'title': buttons2Title,
        'link': {
          'webUrl': buttons2LinkWebUrl,
          'mobileWebUrl': buttons2LinkMobileWebUrl,
        }
      }
    }
  };

  factory FeedConfig.fromJson(Map<String, dynamic> json) {
    final content = json['content'] as Map<String, dynamic>?;
    final itemContent = json['itemContent'] as Map<String, dynamic>?;
    final social = json['social'] as Map<String, dynamic>?;
    final buttons = json['buttons'] as Map<String, dynamic>?;

    return FeedConfig(
      contentTitle: content?['title'],
      contentImageUrl: content?['imageUrl'],
      contentImageWidth: content?['imageWidth'],
      contentImageHeight: content?['imageHeight'],
      contentDescription: content?['description'],
      contentLinkWebUrl: content?['link']?['webUrl'],
      contentLinkMobileWebUrl: content?['link']?['mobileWebUrl'],
      
      itemContentProfileText: itemContent?['profileText'],
      itemContentProfileImageUrl: itemContent?['profileImageUrl'],
      itemContentTitleImageText: itemContent?['titleImageText'],
      itemContentTitleImageUrl: itemContent?['titleImageUrl'],
      itemContentTitleImageCategory: itemContent?['titleImageCategory'],
      itemContentItems: (itemContent?['items'] as List<dynamic>?)
          ?.map((e) => ItemInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      itemContentSum: itemContent?['sum'],
      itemContentSumOp: itemContent?['sumOp'],
      
      socialLikeCount: social?['likeCount'],
      socialCommentCount: social?['commentCount'],
      socialSharedCount: social?['sharedCount'],
      socialViewCount: social?['viewCount'],
      socialSubscriberCount: social?['subscriberCount'],
      
      buttonTitle: json['buttonTitle']?['buttonTitle'],
      
      buttons1Title: buttons?['button1']?['title'],
      buttons1LinkWebUrl: buttons?['button1']?['link']?['webUrl'],
      buttons1LinkMobileWebUrl: buttons?['button1']?['link']?['mobileWebUrl'],
      
      buttons2Title: buttons?['button2']?['title'],
      buttons2LinkWebUrl: buttons?['button2']?['link']?['webUrl'],
      buttons2LinkMobileWebUrl: buttons?['button2']?['link']?['mobileWebUrl'],
    );
  }
}

// [COMMERCE] 쇼핑형: Feed + 가격 정보
class CommerceConfig extends TemplateConfig {
  String title;
  String description;
  String imageUrl;
  String webUrl;
  int regularPrice;
  int? discountPrice;

  CommerceConfig({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.webUrl,
    required this.regularPrice,
    this.discountPrice,
  }) : super('COMMERCE');

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'webUrl': webUrl,
    'regularPrice': regularPrice,
    'discountPrice': discountPrice,
  };

  factory CommerceConfig.fromJson(Map<String, dynamic> json) {
    return CommerceConfig(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      webUrl: json['webUrl'] ?? '',
      regularPrice: json['regularPrice'] ?? 0,
      discountPrice: json['discountPrice'],
    );
  }
}

// [LOCATION] 위치형: Feed + 주소
class LocationConfig extends TemplateConfig {
  String title;
  String description;
  String imageUrl;
  String webUrl;
  String address; // 필수 주소
  String? addressTitle; // 장소명 (선택)

  LocationConfig({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.webUrl,
    required this.address,
    this.addressTitle,
  }) : super('LOCATION');

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'webUrl': webUrl,
    'address': address,
    'addressTitle': addressTitle,
  };

  factory LocationConfig.fromJson(Map<String, dynamic> json) {
    return LocationConfig(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      webUrl: json['webUrl'] ?? '',
      address: json['address'] ?? '',
      addressTitle: json['addressTitle'],
    );
  }
}

// [TEXT] 텍스트형: 텍스트 + 링크 (이미지 없음)
class TextConfig extends TemplateConfig {
  String text;
  String webUrl;
  String buttonTitle;

  TextConfig({
    required this.text,
    required this.webUrl,
    this.buttonTitle = '자세히 보기',
  }) : super('TEXT');

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'text': text,
    'webUrl': webUrl,
    'buttonTitle': buttonTitle,
  };

  factory TextConfig.fromJson(Map<String, dynamic> json) {
    return TextConfig(
      text: json['text'] ?? '',
      webUrl: json['webUrl'] ?? '',
      buttonTitle: json['buttonTitle'] ?? '자세히 보기',
    );
  }
}
