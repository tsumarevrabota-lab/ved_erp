import 'package:flutter/material.dart';
import 'package:myapp/services/auth/auth_service.dart';
import 'package:myapp/style/colors.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  bool _isLogin = true; // Состояние: вход или регистрация
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _inviteController = TextEditingController();
  
  String? _selectedRole;
  final List<String> _roles = ['Руководитель отдела', 'Менеджер'];

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isLogin && _selectedRole == null) {
      _showError("Выберите должность");
      return;
    }

    setState(() => _isLoading = true);

    final error = await _authService.handleAuth(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      firstName: _nameController.text.trim(),
      lastName: _surnameController.text.trim(),
      role: _selectedRole,
      inviteCode: _inviteController.text.trim(),
      isLogin: _isLogin,
    );

    setState(() => _isLoading = false);

    if (error == null) {
      print("Успешно!");
      // Navigator.pushReplacement...
    } else {
      _showError(error);
    }
  }

  void _forgotPassword() {
    if (_emailController.text.isEmpty) {
      _showError("Введите Email для сброса пароля");
      return;
    }
    // Вместо прямой отправки — открываем созданный тобой диалог
    _showResetPasswordDialog();
  }
  void _showResetPasswordDialog() {
  final TextEditingController _inviteDialogController = TextEditingController();
  bool _isDialogLoading = false; // Локальный статус для диалога

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder( // Используем StatefulBuilder для обновления внутри диалога
      builder: (context, setDialogState) => AlertDialog(
        title: const Text("Восстановление доступа"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Введите инвайт-код вашей компании для подтверждения."),
            const SizedBox(height: 15),
            _buildTextField(_inviteDialogController, "Инвайт-код"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isDialogLoading ? null : () => Navigator.pop(context),
            child: const Text("Отмена"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: mainBlue),
            onPressed: _isDialogLoading ? null : () async {
              final email = _emailController.text.trim();
              if (email.isEmpty) {
                _showError("Сначала введите Email в поле входа");
                return;
              }

              setDialogState(() => _isDialogLoading = true);

              final result = await _authService.resetPasswordWithInviteCheck(
                email: email,
                enteredInviteCode: _inviteDialogController.text.trim(),
              );

              if (mounted) {
                Navigator.pop(context); // Закрываем диалог
                if (result == null) {
                  _showSuccess("Инвайт-код подтвержден. Ссылка отправлена на $email");
                } else {
                  _showError(result);
                }
              }
            },
            child: _isDialogLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text("Отправить", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isLogin ? "Вход в систему" : "Регистрация",
                    style: TextStyle(fontSize: 24, color: mainBlue, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),

                  if (!_isLogin) ...[
                    _buildTextField(_nameController, "Имя"),
                    const SizedBox(height: 15),
                    _buildTextField(_surnameController, "Фамилия"),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: _inputDecoration("Должность"),
                      items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (val) => setState(() => _selectedRole = val),
                    ),
                    const SizedBox(height: 15),
                  ],

                  _buildTextField(_emailController, "Email"),
                  const SizedBox(height: 15),
                  _buildTextField(_passwordController, "Пароль", isPass: true),
                  
                  if (!_isLogin) ...[
                    const SizedBox(height: 15),
                    _buildTextField(_inviteController, "Инвайт-код компании"),
                  ],

                  if (_isLogin)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _forgotPassword,
                        child: const Text("Забыли пароль?"),
                      ),
                    ),

                  const SizedBox(height: 20),

                  _isLoading 
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: mainBlue),
                          onPressed: _submit,
                          child: Text(_isLogin ? "Войти" : "Создать аккаунт", style: const TextStyle(color: Colors.white)),
                        ),
                      ),

                  const SizedBox(height: 15),

                  TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(_isLogin ? "Нет аккаунта? Зарегистрироваться" : "Уже есть аккаунт? Войти"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isPass = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      decoration: _inputDecoration(label),
      validator: (val) => val!.isEmpty ? "Заполните поле" : null,
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFF3F3F3), // Твой addGreyLight
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
    );
  }
}