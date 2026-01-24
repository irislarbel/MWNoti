import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mwnoti/template_models.dart';
import 'package:mwnoti/kakao_feed_preview.dart';
import 'package:kakao_flutter_sdk_share/kakao_flutter_sdk_share.dart';

class TemplateEditor extends StatefulWidget {
  const TemplateEditor({super.key});

  @override
  State<TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<TemplateEditor> {
  final _formKey = GlobalKey<FormState>();

  // 현재 편집 중인 설정 객체
  TemplateConfig _currentConfig = TemplateConfig.presets[0]; 

  // content
  final _contentTitleController = TextEditingController();
  final _contentDescriptionController = TextEditingController();
  final _contentImageUrlController = TextEditingController();
  final _contentImageWidthController = TextEditingController();
  final _contentImageHeightController = TextEditingController();
  final _contentLinkWebUrlController = TextEditingController();
  final _contentLinkMobileWebUrlController = TextEditingController();

  // itemContent
  final _itemContentProfileTextController = TextEditingController();
  final _itemContentProfileImageUrlController = TextEditingController();
  final _itemContentTitleImageTextController = TextEditingController();
  final _itemContentTitleImageUrlController = TextEditingController();
  final _itemContentTitleImageCategoryController = TextEditingController();
  final _itemContentSumController = TextEditingController();
  final _itemContentSumOpController = TextEditingController();

  // 아이템 리스트 관리 변수
  List<ItemInfo> _itemInfos = [];

  // social
  final _socialLikeCountController = TextEditingController();
  final _socialCommentCountController = TextEditingController();
  final _socialSharedCountController = TextEditingController();
  final _socialViewCountController = TextEditingController();
  final _socialSubscriberCountController = TextEditingController();

  // buttons
  final _buttons1TitleController = TextEditingController();
  final _buttons1LinkWebUrlController = TextEditingController();
  final _buttons1LinkMobileWebUrlController = TextEditingController();
  final _buttons2TitleController = TextEditingController();
  final _buttons2LinkWebUrlController = TextEditingController();
  final _buttons2LinkMobileWebUrlController = TextEditingController();

  // Others
  final _regularPriceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _addressController = TextEditingController();
  final _textController = TextEditingController(); 
  final _textButtonTitleController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
    
    for (var c in [
      _contentTitleController, _contentDescriptionController, _contentImageUrlController,
      _contentImageWidthController, _contentImageHeightController,
      _contentLinkWebUrlController, _contentLinkMobileWebUrlController,
      _itemContentProfileTextController, _itemContentProfileImageUrlController,
      _itemContentTitleImageTextController, _itemContentTitleImageUrlController,
      _itemContentTitleImageCategoryController, _itemContentSumController, _itemContentSumOpController,
      _socialLikeCountController, _socialCommentCountController, _socialSharedCountController,
      _socialViewCountController, _socialSubscriberCountController,
      _buttons1TitleController, _buttons1LinkWebUrlController, _buttons1LinkMobileWebUrlController,
      _buttons2TitleController, _buttons2LinkWebUrlController, _buttons2LinkMobileWebUrlController,
      _regularPriceController, _discountPriceController, _addressController, _textController, _textButtonTitleController
    ]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (var c in [
      _contentTitleController, _contentDescriptionController, _contentImageUrlController,
      _contentImageWidthController, _contentImageHeightController,
      _contentLinkWebUrlController, _contentLinkMobileWebUrlController,
      _itemContentProfileTextController, _itemContentProfileImageUrlController,
      _itemContentTitleImageTextController, _itemContentTitleImageUrlController,
      _itemContentTitleImageCategoryController, _itemContentSumController, _itemContentSumOpController,
      _socialLikeCountController, _socialCommentCountController, _socialSharedCountController,
      _socialViewCountController, _socialSubscriberCountController,
      _buttons1TitleController, _buttons1LinkWebUrlController, _buttons1LinkMobileWebUrlController,
      _buttons2TitleController, _buttons2LinkWebUrlController, _buttons2LinkMobileWebUrlController,
      _regularPriceController, _discountPriceController, _addressController, _textController, _textButtonTitleController
    ]) {
      c.dispose();
    }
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

  void _syncControllersFromConfig(TemplateConfig config) {
    if (config is FeedConfig) {
      _contentTitleController.text = config.contentTitle ?? '';
      _contentDescriptionController.text = config.contentDescription ?? '';
      _contentImageUrlController.text = config.contentImageUrl ?? '';
      _contentImageWidthController.text = config.contentImageWidth?.toString() ?? '';
      _contentImageHeightController.text = config.contentImageHeight?.toString() ?? '';
      _contentLinkWebUrlController.text = config.contentLinkWebUrl ?? '';
      _contentLinkMobileWebUrlController.text = config.contentLinkMobileWebUrl ?? '';
      
      _itemContentProfileTextController.text = config.itemContentProfileText ?? '';
      _itemContentProfileImageUrlController.text = config.itemContentProfileImageUrl ?? '';
      _itemContentTitleImageTextController.text = config.itemContentTitleImageText ?? '';
      _itemContentTitleImageUrlController.text = config.itemContentTitleImageUrl ?? '';
      _itemContentTitleImageCategoryController.text = config.itemContentTitleImageCategory ?? '';
      
      // 리스트 복사
      _itemInfos = List<ItemInfo>.from(config.itemContentItems ?? []);
      
      _itemContentSumController.text = config.itemContentSum ?? '';
      _itemContentSumOpController.text = config.itemContentSumOp ?? '';

      _socialLikeCountController.text = config.socialLikeCount?.toString() ?? '';
      _socialCommentCountController.text = config.socialCommentCount?.toString() ?? '';
      _socialSharedCountController.text = config.socialSharedCount?.toString() ?? '';
      _socialViewCountController.text = config.socialViewCount?.toString() ?? '';
      _socialSubscriberCountController.text = config.socialSubscriberCount?.toString() ?? '';
      
      _buttons1TitleController.text = config.buttons1Title ?? '';
      _buttons1LinkWebUrlController.text = config.buttons1LinkWebUrl ?? '';
      _buttons1LinkMobileWebUrlController.text = config.buttons1LinkMobileWebUrl ?? '';
      _buttons2TitleController.text = config.buttons2Title ?? '';
      _buttons2LinkWebUrlController.text = config.buttons2LinkWebUrl ?? '';
      _buttons2LinkMobileWebUrlController.text = config.buttons2LinkMobileWebUrl ?? '';

    } else if (config is CommerceConfig) {
      _contentTitleController.text = config.title;
      _contentDescriptionController.text = config.description;
      _contentImageUrlController.text = config.imageUrl;
      _contentLinkWebUrlController.text = config.webUrl;
      _regularPriceController.text = config.regularPrice.toString();
      _discountPriceController.text = config.discountPrice?.toString() ?? '';
    } else if (config is LocationConfig) {
      _contentTitleController.text = config.title;
      _contentDescriptionController.text = config.description;
      _contentImageUrlController.text = config.imageUrl;
      _contentLinkWebUrlController.text = config.webUrl;
      _addressController.text = config.address;
    } else if (config is TextConfig) {
      _textController.text = config.text;
      _contentLinkWebUrlController.text = config.webUrl;
      _textButtonTitleController.text = config.buttonTitle;
    }
  }

  TemplateConfig _generateConfigFromControllers() {
    if (_currentConfig is FeedConfig) {
      return FeedConfig(
        contentTitle: _contentTitleController.text,
        contentDescription: _contentDescriptionController.text,
        contentImageUrl: _contentImageUrlController.text,
        contentImageWidth: int.tryParse(_contentImageWidthController.text),
        contentImageHeight: int.tryParse(_contentImageHeightController.text),
        contentLinkWebUrl: _contentLinkWebUrlController.text,
        contentLinkMobileWebUrl: _contentLinkMobileWebUrlController.text,
        
        itemContentProfileText: _itemContentProfileTextController.text.isEmpty ? null : _itemContentProfileTextController.text,
        itemContentProfileImageUrl: _itemContentProfileImageUrlController.text.isEmpty ? null : _itemContentProfileImageUrlController.text,
        itemContentTitleImageText: _itemContentTitleImageTextController.text.isEmpty ? null : _itemContentTitleImageTextController.text,
        itemContentTitleImageUrl: _itemContentTitleImageUrlController.text.isEmpty ? null : _itemContentTitleImageUrlController.text,
        itemContentTitleImageCategory: _itemContentTitleImageCategoryController.text.isEmpty ? null : _itemContentTitleImageCategoryController.text,
        itemContentItems: _itemInfos.isEmpty ? null : _itemInfos,
        
        itemContentSum: _itemContentSumController.text.isEmpty ? null : _itemContentSumController.text,
        itemContentSumOp: _itemContentSumOpController.text.isEmpty ? null : _itemContentSumOpController.text,
        
        socialLikeCount: int.tryParse(_socialLikeCountController.text),
        socialCommentCount: int.tryParse(_socialCommentCountController.text),
        socialSharedCount: int.tryParse(_socialSharedCountController.text),
        socialViewCount: int.tryParse(_socialViewCountController.text),
        socialSubscriberCount: int.tryParse(_socialSubscriberCountController.text),
        
        buttons1Title: _buttons1TitleController.text.isEmpty ? null : _buttons1TitleController.text,
        buttons1LinkWebUrl: _buttons1LinkWebUrlController.text.isEmpty ? null : _buttons1LinkWebUrlController.text,
        buttons1LinkMobileWebUrl: _buttons1LinkMobileWebUrlController.text.isEmpty ? null : _buttons1LinkMobileWebUrlController.text,

        buttons2Title: _buttons2TitleController.text.isEmpty ? null : _buttons2TitleController.text,
        buttons2LinkWebUrl: _buttons2LinkWebUrlController.text.isEmpty ? null : _buttons2LinkWebUrlController.text,
        buttons2LinkMobileWebUrl: _buttons2LinkMobileWebUrlController.text.isEmpty ? null : _buttons2LinkMobileWebUrlController.text,
      );
    } else if (_currentConfig is CommerceConfig) {
      return CommerceConfig(
        title: _contentTitleController.text,
        description: _contentDescriptionController.text,
        imageUrl: _contentImageUrlController.text,
        webUrl: _contentLinkWebUrlController.text,
        regularPrice: int.tryParse(_regularPriceController.text) ?? 0,
        discountPrice: int.tryParse(_discountPriceController.text),
      );
    } else if (_currentConfig is LocationConfig) {
      return LocationConfig(
        title: _contentTitleController.text,
        description: _contentDescriptionController.text,
        imageUrl: _contentImageUrlController.text,
        webUrl: _contentLinkWebUrlController.text,
        address: _addressController.text,
      );
    } else if (_currentConfig is TextConfig) {
      return TextConfig(
        text: _textController.text,
        webUrl: _contentLinkWebUrlController.text,
        buttonTitle: _textButtonTitleController.text,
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

  // 아이템 추가 다이얼로그
  void _addItem() {
    String item = '';
    String itemOp = '';
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('아이템 추가'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: '항목 이름 (예: 케이크)'),
                onChanged: (v) => item = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '설명/가격 (예: 2000원)'),
                onChanged: (v) => itemOp = v,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
            TextButton(
              onPressed: () {
                if (item.isNotEmpty && itemOp.isNotEmpty) {
                  setState(() {
                    _itemInfos.add(ItemInfo(item: item, itemOp: itemOp));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('추가'),
            ),
          ],
        );
      },
    );
  }

  void _removeItem(int index) {
    setState(() {
      _itemInfos.removeAt(index);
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

                    if (_currentConfig is! TextConfig) ...[
                      _buildTextField('제목', _contentTitleController),
                      const SizedBox(height: 10),
                      _buildTextField('설명', _contentDescriptionController),
                      const SizedBox(height: 10),
                      _buildTextField('이미지 URL', _contentImageUrlController),
                      const SizedBox(height: 10),
                      if (_currentConfig is FeedConfig) ...[
                        Row(
                          children: [
                            Expanded(child: _buildTextField('이미지 너비 (선택)', _contentImageWidthController, isNumber: true)),
                            const SizedBox(width: 10),
                            Expanded(child: _buildTextField('이미지 높이 (선택)', _contentImageHeightController, isNumber: true)),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],

                    if (_currentConfig is FeedConfig) ...[
                      const SizedBox(height: 10),
                      ExpansionTile(
                        title: const Text("아이템 / 프로필 설정 (선택)"),
                        children: [
                          _buildTextField('프로필 텍스트', _itemContentProfileTextController),
                          _buildTextField('프로필 이미지 URL', _itemContentProfileImageUrlController),
                          
                          const Divider(),
                          const Text("아이템 타이틀 (리스트 제목)", style: TextStyle(fontWeight: FontWeight.bold)),
                          _buildTextField('타이틀 텍스트 (예: 추천 메뉴)', _itemContentTitleImageTextController),
                          _buildTextField('타이틀 카테고리 (예: 디저트)', _itemContentTitleImageCategoryController),
                          _buildTextField('타이틀 이미지 URL (작은 아이콘)', _itemContentTitleImageUrlController),
                          
                          // ★ 아이템 리스트 UI
                          const SizedBox(height: 10),
                          const Text("아이템 리스트 (Feed B형)", style: TextStyle(fontWeight: FontWeight.bold)),
                          if (_itemInfos.isNotEmpty)
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _itemInfos.length,
                              itemBuilder: (context, index) {
                                final item = _itemInfos[index];
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(item.item),
                                  subtitle: Text(item.itemOp),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => _removeItem(index),
                                  ),
                                );
                              },
                            ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _addItem,
                              icon: const Icon(Icons.add),
                              label: const Text('아이템 추가'),
                            ),
                          ),
                          _buildTextField('아이템 요약 (예: 총계)', _itemContentSumController),
                          _buildTextField('아이템 요약 값 (예: 15000원)', _itemContentSumOpController),
                        ],
                      ),
                      ExpansionTile(
                        title: const Text("소셜 정보 (좋아요/댓글 등)"),
                        children: [
                          _buildTextField('좋아요 수', _socialLikeCountController, isNumber: true),
                          _buildTextField('댓글 수', _socialCommentCountController, isNumber: true),
                          _buildTextField('공유 수', _socialSharedCountController, isNumber: true),
                          _buildTextField('조회 수', _socialViewCountController, isNumber: true),
                          _buildTextField('구독자 수', _socialSubscriberCountController, isNumber: true),
                        ],
                      ),
                      ExpansionTile(
                        title: const Text("버튼 설정 (최대 2개)"),
                        children: [
                          const Text("추가 버튼 1"),
                          _buildTextField('버튼 1 이름', _buttons1TitleController),
                          _buildTextField('버튼 1 웹 링크', _buttons1LinkWebUrlController),
                          _buildTextField('버튼 1 모바일 링크', _buttons1LinkMobileWebUrlController),
                          const Divider(),
                          const Text("추가 버튼 2"),
                          _buildTextField('버튼 2 이름', _buttons2TitleController),
                          _buildTextField('버튼 2 웹 링크', _buttons2LinkWebUrlController),
                          _buildTextField('버튼 2 모바일 링크', _buttons2LinkMobileWebUrlController),
                        ],
                      ),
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
                      _buildTextField('버튼 이름', _textButtonTitleController),
                      const SizedBox(height: 10),
                    ],

                    _buildTextField('링크 URL', _contentLinkWebUrlController),
                    if (_currentConfig is FeedConfig)
                      _buildTextField('모바일 링크 URL (선택)', _contentLinkMobileWebUrlController),
                    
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
          isDense: true, 
        ),
      ),
    );
  }
}