import 'package:flutter/material.dart';
import 'package:mwnoti/loading_screen.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mwnoti/template_models.dart' as models;
import 'package:mwnoti/template_editor.dart';

void main() {
  runApp(const MaterialApp(
    home: LoadingScreen(),
  ));
}

class MainApp extends StatelessWidget {
  final String platformName; 

  const MainApp({super.key, required this.platformName});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kakao Share Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
        useMaterial3: true,
      ),
      home: MainHomePage(title: '카카오톡 공유하기 데모', platformName: platformName),
    );
  }
}

class MainHomePage extends StatefulWidget {
  final String platformName;
  const MainHomePage({super.key, required this.title, required this.platformName});
  
  final String title;

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  
  void _shareKakao() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString('saved_template_config');
    
    models.TemplateConfig config;
    if (jsonString != null) {
      config = models.TemplateConfig.fromRawJson(jsonString);
    } else {
      config = models.TemplateConfig.presets[0];
    }

    // 템플릿 종류에 따라 카카오 SDK 객체 생성
    DefaultTemplate template;

    if (config is models.FeedConfig) {
      // 1. ItemContent 생성 (조건부)
      ItemContent? itemContent;
      if ((config.itemContentProfileText != null && config.itemContentProfileText!.isNotEmpty) ||
          (config.itemContentItems != null && config.itemContentItems!.isNotEmpty)) {
        itemContent = ItemContent(
          profileText: config.itemContentProfileText?.isEmpty == true ? null : config.itemContentProfileText,
          profileImageUrl: config.itemContentProfileImageUrl != null && config.itemContentProfileImageUrl!.isNotEmpty ? Uri.parse(config.itemContentProfileImageUrl!) : null,
          titleImageText: config.itemContentTitleImageText?.isEmpty == true ? null : config.itemContentTitleImageText,
          titleImageUrl: config.itemContentTitleImageUrl != null && config.itemContentTitleImageUrl!.isNotEmpty ? Uri.parse(config.itemContentTitleImageUrl!) : null,
          titleImageCategory: config.itemContentTitleImageCategory?.isEmpty == true ? null : config.itemContentTitleImageCategory,
          items: config.itemContentItems?.map((e) => ItemInfo(item: e.item, itemOp: e.itemOp)).toList(),
          sum: config.itemContentSum?.isEmpty == true ? null : config.itemContentSum,
          sumOp: config.itemContentSumOp?.isEmpty == true ? null : config.itemContentSumOp,
        );
      }

      // 2. Social 생성 (조건부)
      Social? social;
      if (config.socialLikeCount != null || config.socialCommentCount != null || config.socialSharedCount != null || config.socialViewCount != null || config.socialSubscriberCount != null) {
        social = Social(
          likeCount: config.socialLikeCount,
          commentCount: config.socialCommentCount,
          sharedCount: config.socialSharedCount,
          viewCount: config.socialViewCount,
          subscriberCount: config.socialSubscriberCount,
        );
      }

      // 3. Buttons 생성 (조건부)
      List<Button> buttons = [];
      if (config.buttons1Title != null && config.buttons1Title!.isNotEmpty) {
        buttons.add(Button(
          title: config.buttons1Title!,
          link: Link(
            webUrl: config.buttons1LinkWebUrl != null && config.buttons1LinkWebUrl!.isNotEmpty ? Uri.parse(config.buttons1LinkWebUrl!) : null,
            mobileWebUrl: config.buttons1LinkMobileWebUrl != null && config.buttons1LinkMobileWebUrl!.isNotEmpty ? Uri.parse(config.buttons1LinkMobileWebUrl!) : null,
          ),
        ));
      }
      if (config.buttons2Title != null && config.buttons2Title!.isNotEmpty) {
        buttons.add(Button(
          title: config.buttons2Title!,
          link: Link(
            webUrl: config.buttons2LinkWebUrl != null && config.buttons2LinkWebUrl!.isNotEmpty ? Uri.parse(config.buttons2LinkWebUrl!) : null,
            mobileWebUrl: config.buttons2LinkMobileWebUrl != null && config.buttons2LinkMobileWebUrl!.isNotEmpty ? Uri.parse(config.buttons2LinkMobileWebUrl!) : null,
          ),
        ));
      }

      template = FeedTemplate(
        content: Content(
          title: config.contentTitle ?? '',
          description: (config.contentDescription == null || config.contentDescription!.isEmpty) ? null : config.contentDescription,
          imageUrl: Uri.parse(config.contentImageUrl ?? ''),
          imageWidth: config.contentImageWidth,
          imageHeight: config.contentImageHeight,
          link: Link(
            webUrl: (config.contentLinkWebUrl == null || config.contentLinkWebUrl!.isEmpty) ? null : Uri.parse(config.contentLinkWebUrl!), 
            mobileWebUrl: (config.contentLinkMobileWebUrl == null || config.contentLinkMobileWebUrl!.isEmpty) ? null : Uri.parse(config.contentLinkMobileWebUrl!)
          ),
        ),
        itemContent: itemContent,
        social: social,
        buttons: buttons.isNotEmpty ? buttons : null,
      );
    } else if (config is models.CommerceConfig) {
      template = CommerceTemplate(
        content: Content(
          title: config.title,
          description: config.description.isEmpty ? null : config.description,
          imageUrl: Uri.parse(config.imageUrl),
          link: Link(
            webUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl), 
            mobileWebUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl)
          ),
        ),
        commerce: Commerce(
          regularPrice: config.regularPrice,
          discountPrice: config.discountPrice,
        ),
        buttons: [
          Button(title: '구매하기', link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl))),
        ],
      );
    } else if (config is models.LocationConfig) {
      template = LocationTemplate(
        address: config.address,
        addressTitle: config.addressTitle?.isEmpty == true ? null : config.addressTitle,
        content: Content(
          title: config.title,
          description: config.description.isEmpty ? null : config.description,
          imageUrl: Uri.parse(config.imageUrl),
          link: Link(
            webUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl), 
            mobileWebUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl)
          ),
        ),
        buttons: [
          Button(title: '위치 보기', link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl))),
        ],
      );
    } else if (config is models.TextConfig) {
      template = TextTemplate(
        text: config.text,
        link: Link(
          webUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl), 
          mobileWebUrl: config.webUrl.isEmpty ? null : Uri.parse(config.webUrl)
        ),
        buttonTitle: config.buttonTitle.isEmpty ? null : config.buttonTitle,
      );
    } else {
      // Fallback
      template = FeedTemplate(
        content: Content(title: '오류', imageUrl: Uri.parse(''), link: Link()),
      );
    }

    // 공유 실행
    bool isKakaoTalkSharingAvailable = await ShareClient.instance.isKakaoTalkSharingAvailable();

    if (isKakaoTalkSharingAvailable) {
      try {
        Uri uri = await ShareClient.instance.shareDefault(template: template);
        await ShareClient.instance.launchKakaoTalk(uri);
      } catch (error) {
        debugPrint('카카오톡 공유 실패 $error');
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('공유 실패: $error')));
      }
    } else {
      try {
        Uri shareUrl = await WebSharerClient.instance.makeDefaultUrl(template: template);
        await launchBrowserTab(shareUrl, popupOpen: true);
      } catch (error) {
        debugPrint('공유 실패 $error');
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('공유 실패: $error')));
      }
    }
  }

  void _openTemplateEditor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TemplateEditor()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: _openTemplateEditor,
            icon: const Icon(Icons.settings),
            tooltip: '템플릿 수정',
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '감지된 OS: ${widget.platformName}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const Text(
              '오른쪽 상단의 설정 아이콘을 눌러\n원하는 템플릿(피드, 쇼핑, 위치 등)을 선택하세요.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _shareKakao,
              icon: const Icon(Icons.share),
              label: const Text('카카오톡 공유하기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.yellow, 
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}