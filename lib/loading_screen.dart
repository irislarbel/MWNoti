import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';
import 'package:mwnoti/main.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    _initializeSDK();
  }

  Future<void> _initializeSDK() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    bool isInitialized = false;

    // 초기화가 성공할 때까지 반복 (Retry Loop)
    while (!isInitialized) {
      try {
        await dotenv.load(fileName: ".env");

        String kakaoKey = dotenv.env['KAKAO_NATIVE_APP_KEY'] ?? '';

        if (kakaoKey.isEmpty) {
          throw Exception("KAKAO_NATIVE_APP_KEY is empty");
        }

        KakaoSdk.init(nativeAppKey: kakaoKey);
        
        isInitialized = true; 
        debugPrint("SDK 초기화 성공");

      } catch (e) {
        debugPrint("초기화 실패 (2초 후 재시도): $e");
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    // 기기 정보 확인 (간소화)
    String platformName = 'Unknown';
    bool isWeb = kIsWeb;

    if (isWeb) {
      platformName = 'Web';
    } else {
      try {
        if (Platform.isAndroid) {
          platformName = 'Android';
        } else if (Platform.isIOS) {
          platformName = 'iOS';
        } else if (Platform.isWindows) {
          platformName = 'Windows';
        } else if (Platform.isMacOS) {
          platformName = 'macOS';
        } else if (Platform.isLinux) {
          platformName = 'Linux';
        }
      } catch (e) {
        platformName = 'Error';
      }
    }

    // 루프 탈출 (성공) 후 화면 전환
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainApp(platformName: platformName)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('앱을 준비하는 중입니다...'),
          ],
        ),
      ),
    );
  }
}