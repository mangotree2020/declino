import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/shared_input_provider.dart';
import '../widgets/mode_button.dart';
import 'draft_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Share Intent로 받은 텍스트를 입력 필드에 채우기
    final provider = context.watch<SharedInputProvider>();
    if (provider.sharedText.isNotEmpty && _emailController.text.isEmpty) {
      _emailController.text = provider.sharedText;

      // 2000자 제한을 초과한 경우 사용자에게 알림
      if (provider.wasLimitExceeded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('이메일 내용이 2000자를 초과하여 일부 내용이 제외되었습니다'),
              duration: Duration(seconds: 3),
            ),
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _navigateToDraft(String mode) {
    if (_emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('답장이 필요한 이메일 내용을 붙여넣으세요'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DraftScreen(
          emailContent: _emailController.text,
          mode: mode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Declino'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 앱 소개 텍스트
              Center(
                child: Column(
                  children: [
                    Text(
                      '정중한 답장',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '이메일 답장을 쉽고 빠르게',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 이메일 입력 필드
              Text(
                '답장이 필요한 이메일',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                maxLines: 8,
                minLines: 6,
                decoration: InputDecoration(
                  hintText: '답장이 필요한 이메일 내용을 붙여넣으세요',
                  hintStyle: TextStyle(color: AppTheme.textSecondaryColor.withValues(alpha: 0.6)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.dividerColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppTheme.dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppTheme.accentColor,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: AppTheme.backgroundColor,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 40),

              // 모드 선택 버튼
              Text(
                '답장 유형 선택',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ModeButton(
                    label: '거절',
                    icon: Icons.close,
                    onPressed: () => _navigateToDraft('거절'),
                  ),
                  ModeButton(
                    label: '감사',
                    icon: Icons.thumb_up,
                    onPressed: () => _navigateToDraft('감사'),
                  ),
                  ModeButton(
                    label: '보류',
                    icon: Icons.schedule,
                    onPressed: () => _navigateToDraft('보류'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
