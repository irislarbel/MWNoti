import 'package:flutter/material.dart';
import 'package:mwnoti/loading_screen.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mwnoti/template_models.dart';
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
    
    TemplateConfig config;
    if (jsonString != null) {
      config = TemplateConfig.fromRawJson(jsonString);
    } else {
      config = TemplateConfig.presets[0];
    }

    // 템플릿 종류에 따라 카카오 SDK 객체 생성
    DefaultTemplate template;

    if (config is FeedConfig) {
      template = FeedTemplate(
        content: Content(
          title: config.contentTitle ?? '제목 없음',
          description: config.contentDescription ?? '내용 없음',
          imageUrl: Uri.parse(config.contentImageUrl ?? ''),
          link: Link(
            webUrl: Uri.parse(config.contentLinkWebUrl ?? ''), 
            mobileWebUrl: Uri.parse(config.contentLinkMobileWebUrl ?? '')
          ),
        ),
        buttons: [
          Button(
            title: '자세히 보기', 
            link: Link(
              webUrl: Uri.parse(config.contentLinkWebUrl ?? ''), 
              mobileWebUrl: Uri.parse(config.contentLinkMobileWebUrl ?? '')
            )
          ),
        ],
      );
    } else if (config is CommerceConfig) {
      template = CommerceTemplate(
        content: Content(
          title: config.title,
          description: config.description,
          imageUrl: Uri.parse(config.imageUrl),
          link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl)),
        ),
        commerce: Commerce(
          regularPrice: config.regularPrice,
          discountPrice: config.discountPrice,
        ),
        buttons: [
          Button(title: '구매하기', link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl))),
        ],
      );
    } else if (config is LocationConfig) {
      template = LocationTemplate(
        address: config.address,
        addressTitle: config.addressTitle,
        content: Content(
          title: config.title,
          description: config.description,
          imageUrl: Uri.parse(config.imageUrl),
          link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl)),
        ),
        buttons: [
          Button(title: '위치 보기', link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl))),
        ],
      );
    } else if (config is TextConfig) {
      template = TextTemplate(
        text: config.text,
        link: Link(webUrl: Uri.parse(config.webUrl), mobileWebUrl: Uri.parse(config.webUrl)),
        buttonTitle: config.buttonTitle,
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