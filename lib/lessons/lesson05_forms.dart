import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 5 课】表单与输入
///
/// 表单 = 一组输入控件 + 一套校验规则。
/// Flutter 的做法是把它们包在 Form 里，用 `GlobalKey<FormState>` 来统一控制：
///
///   Form(key: _formKey, child: ...)     把一堆输入框圈起来
///   TextFormField(...)                  带校验能力的输入框
///   _formKey.currentState!.validate()   一次性跑完所有校验
///
/// validator 的规则很简单：**返回 null 表示通过，返回字符串就是错误提示**。
class Lesson05Forms extends StatefulWidget {
  const Lesson05Forms({super.key});

  @override
  State<Lesson05Forms> createState() => _Lesson05FormsState();
}

class _Lesson05FormsState extends State<Lesson05Forms> {
  // GlobalKey 是一把"遥控器"，拿着它就能从外部访问 Form 的状态
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // 每个输入框配一个 Controller，用来读取内容、设置内容、监听变化
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _pwdCtrl = TextEditingController();

  bool _obscurePwd = true;
  bool _autoLogin = true;
  bool _readDoc = false;
  final Set<String> _interests = <String>{};
  String _level = '入门';
  double _hoursPerDay = 2;

  static const List<String> _levelOptions = <String>['入门', '进阶', '熟练'];
  static const List<String> _interestOptions = <String>['布局', '状态管理', '动画', '网络请求'];

  @override
  void initState() {
    super.initState();
    // 默认勾上两个，方便你直接点提交看效果
    _interests.addAll(<String>['布局', '状态管理']);
  }

  @override
  void dispose() {
    // 铁律：所有自己创建的 Controller 都要 dispose，否则会内存泄漏
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LessonScaffold(
      title: '05 表单 Form 与输入校验',
      intro: '别急着写表单校验逻辑，Flutter 已经帮你把"什么时候提示、提示什么"都设计好了。'
          '你只需要给每个输入框写一个 validator 函数，剩下的交给 Form 管理。'
          '试着什么都不填直接点提交，看看会发生什么。',
      children: <Widget>[
        Form(
          key: _formKey,
          // onUserInteraction：用户一旦改过某个输入框，就实时校验它，不用等提交
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionTitle('1. 文本输入 TextFormField'),
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '昵称',
                  hintText: '至少 2 个字',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                // value 是当前输入的内容，返回 null 代表校验通过
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return '昵称不能为空';
                  }
                  if (value.trim().length < 2) {
                    return '昵称至少要 2 个字';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: '邮箱',
                  prefixIcon: Icon(Icons.alternate_email),
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  final String text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return '邮箱不能为空';
                  }
                  // 前端只做基础格式检查，真正的有效性验证交给后端发邮件确认
                  if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(text)) {
                    return '邮箱格式看起来不对';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _pwdCtrl,
                obscureText: _obscurePwd,
                decoration: InputDecoration(
                  labelText: '密码',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  // 输入框右侧的小图标按钮，用来切换密码可见性
                  suffixIcon: IconButton(
                    tooltip: _obscurePwd ? '显示密码' : '隐藏密码',
                    onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                    icon: Icon(_obscurePwd
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return '密码不能为空';
                  }
                  if (value.length < 6) {
                    return '密码至少 6 位';
                  }
                  return null;
                },
              ),

              const SectionTitle('2. 开关 Switch'),
              SwitchListTile(
                value: _autoLogin,
                onChanged: (bool value) => setState(() => _autoLogin = value),
                title: const Text('记住我，自动登录'),
                contentPadding: EdgeInsets.zero,
              ),

              const SectionTitle('3. 多选 Checkbox'),
              // CheckboxListTile 就是把勾选框和整行文字绑在一起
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

              const SectionTitle('4. 单选 ChoiceChip'),
              // 单选的概念：一组选项里只能选一个。
              // 这里用 ChoiceChip 实现，比 Radio 更现代、更好看。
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

              const SectionTitle('5. 滑块 Slider'),
              Text('每天打算学 $_hoursPerDay 小时'),
              Slider(
                value: _hoursPerDay,
                min: 1,
                max: 8,
                // divisions 让滑块只能停在整数刻度上
                divisions: 7,
                label: '$_hoursPerDay 小时',
                onChanged: (double value) => setState(() => _hoursPerDay = value),
              ),

              const SectionTitle('6. 提交'),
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
                  OutlinedButton(onPressed: _reset, child: const Text('重填')),
                ],
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                value: _readDoc,
                onChanged: (bool? v) => setState(() => _readDoc = v ?? false),
                title: const Text('我已阅读并同意《用户协议》'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
              ),
            ],
          ),
        ),

        const NoteBox(
          'Controller 与 State 的区别：\n'
          '· TextEditingController 负责“输入框里的文字”，由输入框自己直接读写，不需要 setState\n'
          '· 其他控件（开关、勾选、滑块）靠 value + onChanged + setState 驱动\n'
          '所以你会看到三种写法混在一起，这是正常的。',
        ),
        const NoteBox(
          '动手练习：给密码框再加一条规则 —— 必须同时包含字母和数字，'
          '提示语写"密码需要字母和数字组合"。用 RegExp 判断即可。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }

  /// 提交：先校验，通过了再做后续动作
  void _submit() {
    // validate() 会跑一遍所有 validator，只要有一个返回非 null 就整体为 false
    if (!(_formKey.currentState?.validate() ?? false)) {
      _toast('还有输入项没填对，看看红色的提示文字');
      return;
    }

    final String summary = '昵称：${_nameCtrl.text.trim()}\n'
        '邮箱：${_emailCtrl.text.trim()}\n'
        '密码长度：${_pwdCtrl.text.length} 位\n'
        '当前水平：$_level\n'
        '每天学习：$_hoursPerDay 小时\n'
        '感兴趣：${_interests.isEmpty ? "还没选" : _interests.join('、')}\n'
        '自动登录：${_autoLogin ? "是" : "否"}';

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('校验通过，这是你要提交的数据'),
          content: Text(summary),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }

  /// 重置：清空输入和所有选项
  void _reset() {
    // reset() 会把输入框恢复到初始值，并清掉错误提示
    _formKey.currentState?.reset();
    _nameCtrl.clear();
    _emailCtrl.clear();
    _pwdCtrl.clear();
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

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1400),
        ),
      );
  }
}
