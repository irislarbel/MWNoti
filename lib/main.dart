import 'package:flutter/material.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // .env 파일 로드 (환경 변수 관리)
  await dotenv.load(fileName: ".env");

  // .env에서 네이티브 앱 키 가져오기
  String kakaoKey = dotenv.env['KAKAO_NATIVE_APP_KEY'] ?? '';

  // 키가 비어있으면 경고 로그 출력
  if (kakaoKey.isEmpty) {
    debugPrint('.env파일에 KAKAO_NATIVE_APP_KEY가 없음');
  }

  KakaoSdk.init(nativeAppKey: kakaoKey);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kakao Share Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: '카카오톡 공유하기 데모'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  
  // 카카오톡 공유 함수
  void _shareKakao() async {
    // 기본 템플릿 만들기 (Feed 타입)
    final FeedTemplate defaultFeed = FeedTemplate(
      content: Content(
        title: '오늘의 디저트',
        description: '아메리카노, 빵, 케익',
        imageUrl: Uri.parse(
            'https://mud-kage.kakao.com/dn/NTmhS/btqfEUdFAUf/FjKzkZsnoeE4o19klTOVI1/openlink_640x640s.jpg'),
        link: Link(
            webUrl: Uri.parse('https://developers.kakao.com'),
            mobileWebUrl: Uri.parse('https://developers.kakao.com')),
      ),
      buttons: [
        Button(
          title: '자세히 보기',
          link: Link(
            webUrl: Uri.parse('https://developers.kakao.com'),
            mobileWebUrl: Uri.parse('https://developers.kakao.com'),
          ),
        ),
      ],
    );

    // 카카오톡 설치 여부 확인
    bool isKakaoTalkSharingAvailable = await ShareClient.instance.isKakaoTalkSharingAvailable();

    if (isKakaoTalkSharingAvailable) {
      try {
        Uri uri = await ShareClient.instance.shareDefault(template: defaultFeed);
        await ShareClient.instance.launchKakaoTalk(uri);
        print('카카오톡 공유 완료');
      } catch (error) {
        print('카카오톡 공유 실패 $error');
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('공유 실패: $error')));
        }
      }
    } else {
      try {
        Uri shareUrl = await WebSharerClient.instance.makeDefaultUrl(template: defaultFeed);
        await launchBrowserTab(shareUrl, popupOpen: true);
      } catch (error) {
        print('카카오톡 공유 실패 $error');
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('공유 실패: $error')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              '아래 버튼을 눌러 메시지를 보내보세요.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _shareKakao,
              icon: const Icon(Icons.share),
              label: const Text('카카오톡 공유하기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.yellow, // 카카오 컬러 느낌
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}