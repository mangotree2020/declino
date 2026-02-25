import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'core/app_theme.dart';
import 'providers/shared_input_provider.dart';
import 'providers/llm_provider.dart';
import 'providers/history_provider.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  await dotenv.load(fileName: '.env');
  runApp(const DeclinoApp());
}

class DeclinoApp extends StatelessWidget {
  const DeclinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SharedInputProvider()),
        ChangeNotifierProvider(create: (_) => LLMProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'Declino',
        theme: AppTheme.lightTheme,
        home: const HomeScreenWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// HomeScreen을 래핑하여 receive_sharing_intent를 처리
class HomeScreenWrapper extends StatefulWidget {
  const HomeScreenWrapper({super.key});

  @override
  State<HomeScreenWrapper> createState() => _HomeScreenWrapperState();
}

class _HomeScreenWrapperState extends State<HomeScreenWrapper> {
  @override
  void initState() {
    super.initState();
    _initReceiveSharingIntent();
  }

  void _initReceiveSharingIntent() {
    // 앱이 꺼진 상태에서 Share Intent로 실행된 경우
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
        _handleSharedText(value.first.path);
      }
    });

    // 앱이 실행 중인 상태에서 Share Intent 수신
    ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty && value.first.type == SharedMediaType.text) {
        _handleSharedText(value.first.path);
      }
    });
  }

  void _handleSharedText(String text) {
    if (!mounted) return;
    final provider = context.read<SharedInputProvider>();
    provider.setSharedText(text);
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
