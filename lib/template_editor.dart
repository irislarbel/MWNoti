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
  TemplateConfig _currentConfig = TemplateConfig.presets[0]; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString('saved_template_config');
    if (jsonString != null) _currentConfig = TemplateConfig.fromRawJson(jsonString);
    else _currentConfig = TemplateConfig.presets[0];
    setState(() { _isLoading = false; });
  }

  Future<void> _saveConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_template_config', _currentConfig.toRawJson());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('저장되었습니다.')));
      Navigator.pop(context, true);
    }
  }

  void _applyPreset(int index) {
    setState(() { _currentConfig = TemplateConfig.presets[index]; });
  }

  void _handleAction(SectionType type, ActionType action, {int? index}) {
    if (action == ActionType.delete) {
      _deleteSection(type, index);
    } else {
      _openDialog(type, index);
    }
  }

  void _deleteSection(SectionType type, int? index) {
    setState(() {
      final c = _currentConfig;
      if (c is FeedConfig) {
        switch (type) {
          case SectionType.profile: 
            c.itemContentProfileText = null; 
            c.itemContentProfileImageUrl = null; 
            break;
          case SectionType.itemTitle: 
            c.itemContentTitleImageText = null; 
            c.itemContentTitleImageUrl = null;
            c.itemContentTitleImageCategory = null;
            break;
          case SectionType.mainImage: c.contentImageUrl = null; break;
          case SectionType.title: c.contentTitle = null; break;
          case SectionType.description: c.contentDescription = null; break;
          case SectionType.itemListItem: if (index != null) c.itemContentItems?.removeAt(index); break;
          case SectionType.itemSum: c.itemContentSum = null; break;
          case SectionType.social: c.socialLikeCount = null; c.socialCommentCount = null; break;
          case SectionType.button1: c.buttons1Title = null; break;
          case SectionType.button2: c.buttons2Title = null; break;
          default: break;
        }
      }
    });
  }

  void _openDialog(SectionType type, int? index) {
    showDialog(
      context: context,
      builder: (context) => _SectionEditorDialog(
        config: _currentConfig,
        sectionType: type,
        itemIndex: index,
        onSave: (updated) => setState(() { _currentConfig = updated; }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('템플릿 정밀 디자인')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(TemplateConfig.presets.length, (i) {
                        final p = TemplateConfig.presets[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(p is FeedConfig ? "피드" : p is CommerceConfig ? "쇼핑" : p is LocationConfig ? "위치" : "텍스트"),
                            selected: _currentConfig.type == p.type,
                            onSelected: (val) { if (val) _applyPreset(i); },
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                ElevatedButton.icon(onPressed: _saveConfig, icon: const Icon(Icons.save), label: const Text('저장')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Container(
              color: const Color(0xFFF5F5F5),
              alignment: Alignment.center,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 100),
                child: KakaoFeedPreview(config: _currentConfig, onAction: _handleAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionEditorDialog extends StatefulWidget {
  final TemplateConfig config;
  final SectionType sectionType;
  final int? itemIndex;
  final Function(TemplateConfig) onSave;

  const _SectionEditorDialog({required this.config, required this.sectionType, this.itemIndex, required this.onSave});

  @override State<_SectionEditorDialog> createState() => _SectionEditorDialogState();
}

class _SectionEditorDialogState extends State<_SectionEditorDialog> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    final c = widget.config;
    if (c is FeedConfig) {
      switch (widget.sectionType) {
        case SectionType.profile:
          _set('text', c.itemContentProfileText);
          _set('img', c.itemContentProfileImageUrl);
          break;
        case SectionType.itemTitle:
          _set('text', c.itemContentTitleImageText);
          _set('img', c.itemContentTitleImageUrl);
          break;
        case SectionType.mainImage:
          _set('url', c.contentImageUrl);
          break;
        case SectionType.title:
          _set('val', c.contentTitle);
          _set('url', c.contentLinkWebUrl);
          break;
        case SectionType.description:
          _set('val', c.contentDescription);
          break;
        case SectionType.itemListItem:
          if (widget.itemIndex != null) {
            final item = c.itemContentItems![widget.itemIndex!];
            _set('name', item.item);
            _set('val', item.itemOp);
          } else {
            _set('name', '');
            _set('val', '');
          }
          break;
        case SectionType.itemSum:
          _set('label', c.itemContentSum);
          _set('val', c.itemContentSumOp);
          break;
        case SectionType.social:
          _set('like', c.socialLikeCount?.toString());
          _set('comment', c.socialCommentCount?.toString());
          break;
        case SectionType.button1:
          _set('text', c.buttons1Title);
          _set('url', c.buttons1LinkWebUrl);
          break;
        case SectionType.button2:
          _set('text', c.buttons2Title);
          _set('url', c.buttons2LinkWebUrl);
          break;
        default: break;
      }
    } else if (c is CommerceConfig) {
      if (widget.sectionType == SectionType.title) _set('val', c.title);
      if (widget.sectionType == SectionType.commercePrice) { _set('reg', c.regularPrice.toString()); _set('dis', c.discountPrice?.toString()); }
    }
  }

  void _set(String k, String? v) => _controllers[k] = TextEditingController(text: v ?? '');
  String _get(String k) => _controllers[k]?.text ?? '';

  void _save() {
    final c = widget.config;
    if (c is FeedConfig) {
      switch (widget.sectionType) {
        case SectionType.profile: c.itemContentProfileText = _get('text'); c.itemContentProfileImageUrl = _get('img'); break;
        case SectionType.itemTitle: c.itemContentTitleImageText = _get('text'); c.itemContentTitleImageUrl = _get('img'); break;
        case SectionType.mainImage: c.contentImageUrl = _get('url'); break;
        case SectionType.title: c.contentTitle = _get('val'); c.contentLinkWebUrl = _get('url'); c.contentLinkMobileWebUrl = _get('url'); break;
        case SectionType.description: c.contentDescription = _get('val'); break;
        case SectionType.itemListItem:
          final ni = ItemInfo(item: _get('name'), itemOp: _get('val'));
          if (widget.itemIndex != null) c.itemContentItems![widget.itemIndex!] = ni;
          else { c.itemContentItems ??= []; c.itemContentItems!.add(ni); }
          break;
        case SectionType.itemSum: c.itemContentSum = _get('label'); c.itemContentSumOp = _get('val'); break;
        case SectionType.social: c.socialLikeCount = int.tryParse(_get('like')); c.socialCommentCount = int.tryParse(_get('comment')); break;
        case SectionType.button1: c.buttons1Title = _get('text'); c.buttons1LinkWebUrl = _get('url'); c.buttons1LinkMobileWebUrl = _get('url'); break;
        case SectionType.button2: c.buttons2Title = _get('text'); c.buttons2LinkWebUrl = _get('url'); c.buttons2LinkMobileWebUrl = _get('url'); break;
        default: break;
      }
    }
    widget.onSave(c);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('상세 수정'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: _fields())),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')), ElevatedButton(onPressed: _save, child: const Text('적용'))],
    );
  }

  List<Widget> _fields() {
    final res = <Widget>[];
    void add(String k, String l, {bool n = false}) => res.add(Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: _controllers[k], keyboardType: n ? TextInputType.number : TextInputType.text, decoration: InputDecoration(labelText: l, border: const OutlineInputBorder(), isDense: true))));
    
    final t = widget.sectionType;
    if (t == SectionType.profile || t == SectionType.itemTitle) { add('text', '텍스트'); add('img', '이미지 URL'); }
    else if (t == SectionType.mainImage) { add('url', '이미지 URL'); }
    else if (t == SectionType.title) { add('val', '제목'); add('url', '클릭 시 이동 링크'); }
    else if (t == SectionType.description) { add('val', '설명'); }
    else if (t == SectionType.itemListItem) { add('name', '항목 이름'); add('val', '값/가격'); }
    else if (t == SectionType.itemSum) { add('label', '요약 라벨'); add('val', '요약 값'); }
    else if (t == SectionType.social) { add('like', '좋아요 수', n: true); add('comment', '댓글 수', n: true); }
    else if (t == SectionType.button1 || t == SectionType.button2) { add('text', '버튼 이름'); add('url', '이동 링크'); }
    return res;
  }
}