import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mwnoti/template_models.dart';
import 'package:mwnoti/kakao_feed_preview.dart';

class TemplateEditor extends StatefulWidget {
  const TemplateEditor({super.key});

  @override
  State<TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<TemplateEditor> {
  final _formKey = GlobalKey<FormState>();

  // 현재 편집 중인 설정 객체 (기본값: Feed)
  TemplateConfig _currentConfig = TemplateConfig.presets[0]; 

  // --- 컨트롤러 모음 ---
  final _titleController = TextEditingController(); // contentTitle
  final _descController = TextEditingController();  // contentDescription
  final _imageUrlController = TextEditingController(); // contentImageUrl
  final _webUrlController = TextEditingController(); // contentLinkWebUrl
  
  // Commerce 전용
  final _regularPriceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  
  // Location 전용
  final _addressController = TextEditingController();
  
  // Text 전용
  final _textController = TextEditingController(); 
  final _buttonTitleController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
    
    _addListener(_titleController);
    _addListener(_descController);
    _addListener(_imageUrlController);
    _addListener(_textController);
    _addListener(_addressController);
    _addListener(_regularPriceController);
    _addListener(_discountPriceController);
  }

  void _addListener(TextEditingController controller) {
    controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _imageUrlController.dispose();
    _webUrlController.dispose();
    _regularPriceController.dispose();
    _discountPriceController.dispose();
    _addressController.dispose();
    _textController.dispose();
    _buttonTitleController.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString('saved_template_config');
    
    if (jsonString != null) {
      _currentConfig = TemplateConfig.fromRawJson(jsonString);
    } else {
      _currentConfig = TemplateConfig.presets[0];
    }

    _syncControllersFromConfig(_currentConfig);

    setState(() {
      _isLoading = false;
    });
  }

  // 객체 -> 컨트롤러 값 채우기
  void _syncControllersFromConfig(TemplateConfig config) {
    if (config is FeedConfig) {
      _titleController.text = config.contentTitle ?? '';
      _descController.text = config.contentDescription ?? '';
      _imageUrlController.text = config.contentImageUrl ?? '';
      _webUrlController.text = config.contentLinkWebUrl ?? '';
    } else if (config is CommerceConfig) {
      _titleController.text = config.title;
      _descController.text = config.description;
      _imageUrlController.text = config.imageUrl;
      _webUrlController.text = config.webUrl;
      _regularPriceController.text = config.regularPrice.toString();
      _discountPriceController.text = config.discountPrice?.toString() ?? '';
    } else if (config is LocationConfig) {
      _titleController.text = config.title;
      _descController.text = config.description;
      _imageUrlController.text = config.imageUrl;
      _webUrlController.text = config.webUrl;
      _addressController.text = config.address;
    } else if (config is TextConfig) {
      _textController.text = config.text;
      _webUrlController.text = config.webUrl;
      _buttonTitleController.text = config.buttonTitle;
    }
  }

  // 컨트롤러 -> 객체 생성
  TemplateConfig _generateConfigFromControllers() {
    if (_currentConfig is FeedConfig) {
      return FeedConfig(
        contentTitle: _titleController.text,
        contentDescription: _descController.text,
        contentImageUrl: _imageUrlController.text,
        contentLinkWebUrl: _webUrlController.text,
        contentLinkMobileWebUrl: _webUrlController.text, // 모바일 웹 URL도 동일하게 설정
      );
    } else if (_currentConfig is CommerceConfig) {
      return CommerceConfig(
        title: _titleController.text,
        description: _descController.text,
        imageUrl: _imageUrlController.text,
        webUrl: _webUrlController.text,
        regularPrice: int.tryParse(_regularPriceController.text) ?? 0,
        discountPrice: int.tryParse(_discountPriceController.text),
      );
    } else if (_currentConfig is LocationConfig) {
      return LocationConfig(
        title: _titleController.text,
        description: _descController.text,
        imageUrl: _imageUrlController.text,
        webUrl: _webUrlController.text,
        address: _addressController.text,
      );
    } else if (_currentConfig is TextConfig) {
      return TextConfig(
        text: _textController.text,
        webUrl: _webUrlController.text,
        buttonTitle: _buttonTitleController.text,
      );
    }
    return TemplateConfig.presets[0];
  }

  Future<void> _saveConfig() async {
    if (_formKey.currentState!.validate()) {
      final newConfig = _generateConfigFromControllers();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_template_config', newConfig.toRawJson());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('저장되었습니다.')));
        Navigator.pop(context, true);
      }
    }
  }

  void _applyPreset(int index) {
    final preset = TemplateConfig.presets[index];
    setState(() {
      _currentConfig = preset;
      _syncControllersFromConfig(preset);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    final previewConfig = _generateConfigFromControllers();

    return Scaffold(
      appBar: AppBar(title: const Text('템플릿 에디터')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: KakaoFeedPreview(config: previewConfig)), 
                    const SizedBox(height: 20),

                    const Text('템플릿 타입 선택:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 50,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: TemplateConfig.presets.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final p = TemplateConfig.presets[index];
                          String label = p.type;
                          if (p is FeedConfig) label = "기본 피드";
                          if (p is CommerceConfig) label = "쇼핑";
                          if (p is LocationConfig) label = "위치/지도";
                          if (p is TextConfig) label = "텍스트만";
                          
                          return ChoiceChip(
                            label: Text(label),
                            selected: _currentConfig.type == p.type,
                            onSelected: (selected) {
                              if (selected) _applyPreset(index);
                            },
                          );
                        },
                      ),
                    ),
                    const Divider(height: 30),

                    // 동적 입력 폼
                    if (_currentConfig is FeedConfig || _currentConfig is CommerceConfig || _currentConfig is LocationConfig) ...[
                      _buildTextField('제목', _titleController),
                      const SizedBox(height: 10),
                      _buildTextField('설명', _descController),
                      const SizedBox(height: 10),
                      _buildTextField('이미지 URL', _imageUrlController),
                      const SizedBox(height: 10),
                    ],

                    if (_currentConfig is CommerceConfig) ...[
                       Container(
                        padding: const EdgeInsets.all(10),
                        color: Colors.orange[50],
                        child: Row(children: [
                          Expanded(child: _buildTextField('정가', _regularPriceController, isNumber: true)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildTextField('할인가', _discountPriceController, isNumber: true)),
                        ]),
                       ),
                       const SizedBox(height: 10),
                    ],

                    if (_currentConfig is LocationConfig) ...[
                      _buildTextField('주소', _addressController),
                      const SizedBox(height: 10),
                    ],

                    if (_currentConfig is TextConfig) ...[
                      _buildTextField('메시지 내용', _textController, maxLines: 3),
                      const SizedBox(height: 10),
                      _buildTextField('버튼 이름', _buttonTitleController),
                      const SizedBox(height: 10),
                    ],

                    _buildTextField('링크 URL', _webUrlController),
                    
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _saveConfig,
                      child: const Text('저장하기', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        // 일부 필드는 선택사항일 수 있으므로 필수 체크 완화 가능
        if (value == null || value.isEmpty) return '입력해주세요';
        return null;
      },
    );
  }
}
