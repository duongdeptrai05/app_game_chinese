import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/vocabulary_service.dart';
import 'main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLogin = true;
  bool isLoading = false;
  String? errorMessage;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      if (isLogin) {
        await AuthService.instance.login(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        if (passwordController.text.trim().length < 6) {
          setState(() {
            errorMessage = 'Mật khẩu phải từ 6 ký tự trở lên.';
            isLoading = false;
          });
          return;
        }
        await AuthService.instance.signUp(
          username: usernameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      await VocabularyService.instance.seedStarterWordsIfEmpty();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = _mapAuthError(e);
      });
    } on FirebaseException catch (e) {
      setState(() {
        errorMessage = _mapFirestoreError(e);
      });
    } on Exception catch (e) {
      setState(() {
        errorMessage = _mapError(e);
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email đã được đăng ký.';
      case 'invalid-email':
        return 'Email không hợp lệ.';
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không đúng.';
      case 'operation-not-allowed':
        return 'Chưa bật đăng nhập Email/Password trên Firebase Console.\n'
            'Vào Authentication → Sign-in method → Email/Password → Bật.';
      case 'configuration-not-found':
        return 'Firebase Authentication chưa được kích hoạt.\n'
            'Vào Firebase Console → Authentication → Get started → bật Email/Password.';
      default:
        return 'Lỗi đăng nhập (${e.code}): ${e.message ?? "Vui lòng thử lại."}';
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Không có quyền ghi Firestore.\n'
            'Tạo Firestore Database và cập nhật Rules cho phép user đã đăng nhập.';
      case 'unavailable':
      case 'failed-precondition':
        return 'Firestore chưa được bật hoặc chưa tạo database.\n'
            'Vào Firebase Console → Firestore Database → Create database.';
      default:
        return 'Lỗi lưu dữ liệu (${e.code}): ${e.message ?? "Kiểm tra Firestore trên Firebase Console."}';
    }
  }

  String _mapError(Exception e) {
    final msg = e.toString();
    if (msg.contains('email-already-in-use')) return 'Email đã được đăng ký.';
    if (msg.contains('user-not-found') || msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Email hoặc mật khẩu không đúng.';
    }
    if (msg.contains('invalid-email')) return 'Email không hợp lệ.';
    if (msg.contains('weak-password')) return 'Mật khẩu quá yếu.';
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_stories, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text(
                    'CHINESE PRO',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Text(
                              isLogin ? 'Đăng Nhập' : 'Đăng Ký',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 24),
                            if (!isLogin)
                              TextFormField(
                                controller: usernameController,
                                decoration: const InputDecoration(
                                  labelText: 'Tên hiển thị',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (v) =>
                                    !isLogin && (v == null || v.trim().isEmpty) ? 'Nhập tên hiển thị' : null,
                              ),
                            if (!isLogin) const SizedBox(height: 16),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Nhập email';
                                if (!v.contains('@')) return 'Email không hợp lệ';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: passwordController,
                              decoration: const InputDecoration(
                                labelText: 'Mật khẩu',
                                prefixIcon: Icon(Icons.lock_outline),
                              ),
                              obscureText: true,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Nhập mật khẩu' : null,
                            ),
                            const SizedBox(height: 24),
                            if (errorMessage != null) ...[
                              Text(errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                              const SizedBox(height: 16),
                            ],
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Text(isLogin ? 'ĐĂNG NHẬP' : 'ĐĂNG KÝ'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => setState(() {
                                        isLogin = !isLogin;
                                        errorMessage = null;
                                      }),
                              child: Text(
                                isLogin ? 'Chưa có tài khoản? Đăng ký ngay' : 'Đã có tài khoản? Đăng nhập',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
