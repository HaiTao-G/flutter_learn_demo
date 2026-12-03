import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 5 课：表单容器（[Form]）、输入控制器（[TextEditingController]）与组合校验。
///
/// 【Java 视角对照】：
/// 1. **声明式参数校验**：[TextFormField.validator] 类似 Spring / Jakarta Bean Validation 的 `@NotBlank`、`@Email`、`@Size`；
///    约定返回 `null` 代表校验通过，返回非空 `String` 则自动在输入框下方渲染红色错误提示。
/// 2. **[GlobalKey] 的定位**：在声明式框架中极少直接拿子组件引用，[GlobalKey] 是少数合法的“跨树句柄”，
///    通过 `_formKey.currentState?.validate()` 一键触发包裹在 [Form] 内的全部字段校验器。
/// 3. **正则表达式预编译**：与 Java `static final Pattern EMAIL_PATTERN = Pattern.compile(...)` 一致，
///    将正则提为 `static final RegExp` 避免每次按键实时校验时重复编译状态机。
class Lesson05Forms extends StatefulWidget {
  /// 创建第 5 课页面 [Lesson05Forms]。
  const Lesson05Forms({super.key});

  @override
  State<Lesson05Forms> createState() => _Lesson05FormsState();
}

class _Lesson05FormsState extends State<Lesson05Forms> {
  // 预编译邮箱格式校验正则，避免在高频输入回调中重复实例化。
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');

  static const List<String> _levelOptions = <String>['入门', '进阶', '熟练'];
  static const List<String> _interestOptions = <String>[
    '布局',
    '状态管理',
    '动画',
    '网络请求',
  ];

  // 持有 Form 内部 FormState 的跨组件钥匙，用于统一触发 validate() / reset() / save()。
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // 文本输入控制器：负责读取/回填文本以及监听光标与输入变化（用完必须在 dispose 中释放）。
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _pwdCtrl = TextEditingController();

  bool _obscurePwd = true;
  bool _autoLogin = true;
  bool _readDoc = false;
  final Set<String> _interests = <String>{};
  String _level = '入门';
  double _hoursPerDay = 2;

  @override
  void initState() {
    super.initState();
    // 初始化默认勾选项（等价于 @PostConstruct 初始化默认值）。
    _interests.addAll(<String>['布局', '状态管理']);
  }

  @override
  void dispose() {
    // 释放全部 TextEditingController，避免底层监听器与原生输入通道发生内存泄漏。
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LessonScaffold(
      title: '05 表单 Form 与输入校验',
      intro:
          'Form 容器负责聚合所有子表单项的校验状态。你可以直接点击底部“提交表单”，'
          '观察未填必填项与未勾选协议时的拦截反馈。',
      children: <Widget>[
        Form(
          key: _formKey,
          // onUserInteraction：用户首次交互后实时校验对应字段；交互前保持安静不提前报红。
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionTitle('1. 文本输入与规则校验（TextFormField）'),
              TextFormField(
                controller: _nameCtrl,
                // 将软键盘右下角回车键设为“下一项”，提升移动端连续填写体验。
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '昵称',
                  hintText: '至少 2 个字符',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  final String text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return '昵称不能为空';
                  }
                  if (text.length < 2) {
                    return '昵称至少需要 2 个字符';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailCtrl,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: '邮箱',
                  hintText: 'example@domain.com',
                  prefixIcon: Icon(Icons.alternate_email),
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  final String text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return '邮箱不能为空';
                  }
                  // 客户端做基础语法快速失败（Fail-Fast），最终真实性与防篡改仍需后端兜底校验。
                  if (!_emailRegex.hasMatch(text)) {
                    return '请输入合法的邮箱地址';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _pwdCtrl,
                obscureText: _obscurePwd,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: '密码',
                  hintText: '至少 6 位',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _obscurePwd ? '显示明文' : '隐藏密码',
                    onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                    icon: Icon(
                      _obscurePwd
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return '密码不能为空';
                  }
                  if (value.length < 6) {
                    return '密码长度不能少于 6 位';
                  }
                  return null;
                },
              ),

              const SectionTitle('2. 布尔开关（SwitchListTile）'),
              SwitchListTile(
                value: _autoLogin,
                onChanged: (bool value) => setState(() => _autoLogin = value),
                title: const Text('保持登录状态（自动续期 Token）'),
                contentPadding: EdgeInsets.zero,
              ),

              const SectionTitle('3. 多选集合（CheckboxListTile + Set）'),
              ..._interestOptions.map((String item) {
                return CheckboxListTile(
                  value: _interests.contains(item),
                  onChanged: (bool? checked) {
                    setState(() {
                      if (checked ?? false) {
                        _interests.add(item);
                      } else {
                        _interests.remove(item);
                      }
                    });
                  },
                  title: Text(item),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                );
              }),

              const SectionTitle('4. 离散单选（ChoiceChip）'),
              Wrap(
                spacing: 8,
                children: _levelOptions.map((String option) {
                  return ChoiceChip(
                    label: Text(option),
                    selected: _level == option,
                    onSelected: (_) => setState(() => _level = option),
                  );
                }).toList(),
              ),

              const SectionTitle('5. 刻度滑块（Slider）'),
              Text('每日计划投入：${_hoursPerDay.toInt()} 小时'),
              Slider(
                value: _hoursPerDay,
                min: 1,
                max: 8,
                // 将 [1, 8] 区间均分为 7 段，使滑块精确吸附在整数刻度上。
                divisions: 7,
                label: '${_hoursPerDay.toInt()} 小时',
                onChanged: (double value) =>
                    setState(() => _hoursPerDay = value),
              ),

              const SectionTitle('6. 协议勾选与表单提交'),
              CheckboxListTile(
                value: _readDoc,
                onChanged: (bool? v) => setState(() => _readDoc = v ?? false),
                title: const Text('我已阅读并同意《用户服务协议》'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('提交表单'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(onPressed: _reset, child: const Text('重置')),
                ],
              ),
            ],
          ),
        ),

        const NoteBox(
          '为什么输入框用 `TextEditingController`，而开关/复选框用 `bool + setState`？\n'
          '· 文本输入不仅包含字符串，还包含光标选区、输入法组合态（IME Composing，如中文拼音未上屏阶段），由专用 Controller 维护状态可避免每次敲击重绘整个表单；\n'
          '· 布尔开关、单选芯片结构极简，直接走受控属性 + `setState` 更直观。',
        ),
        const NoteBox(
          '动手练习：增强密码框的 `validator` —— 要求密码必须同时包含字母与数字（提示：可用 `RegExp(r"[A-Za-z]")` 与 `RegExp(r"\\d")` 组合判断）。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }

  void _submit() {
    // 第一步：触发 Form 内所有 TextFormField 的 validator。
    final bool isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      _showSnack('请先修正标红的表单项');
      return;
    }

    // 第二步：校验非 TextFormField 托管的业务前置条件（如勾选用户协议）。
    if (!_readDoc) {
      _showSnack('提交前请先勾选同意《用户服务协议》');
      return;
    }

    // 收起软键盘焦点。
    FocusScope.of(context).unfocus();

    final String summary =
        '昵称：${_nameCtrl.text.trim()}\n'
        '邮箱：${_emailCtrl.text.trim()}\n'
        '密码长度：${_pwdCtrl.text.length} 位\n'
        '当前阶段：$_level\n'
        '每日投入：${_hoursPerDay.toInt()} 小时\n'
        '关注领域：${_interests.isEmpty ? "未选择" : _interests.join('、')}\n'
        '保持登录：${_autoLogin ? "是" : "否"}';

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('校验通过，待提交载荷（Payload）'),
          content: Text(summary),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('确认'),
            ),
          ],
        );
      },
    );
  }

  void _reset() {
    _nameCtrl.clear();
    _emailCtrl.clear();
    _pwdCtrl.clear();
    // reset() 会清除所有 TextFormField 当前显示的错误提示状态。
    _formKey.currentState?.reset();
    setState(() {
      _obscurePwd = true;
      _autoLogin = true;
      _readDoc = false;
      _interests
        ..clear()
        ..addAll(<String>['布局', '状态管理']);
      _level = '入门';
      _hoursPerDay = 2;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1500),
        ),
      );
  }
}
