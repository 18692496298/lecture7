import 'package:flutter/material.dart';
import 'pages/about_page.dart';
import 'pages/home_page.dart';
import 'pages/list_page.dart';
import 'pages/detail_page.dart';

void main() => runApp(const AppSkeleton());

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'app_skeleton · 三页闭环',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        fontFamily: 'AppCJK',
      ),
      // 命名路由表（不少于 4 条，全部命名式）
      routes: {
        '/': (context) => const HomePage(),
        '/home': (context) => const HomePage(),        // 主入口别名
        '/list': (context) => const ListPage(),         // 分类列表页
        '/detail': (context) => const DetailPage(),     // 详情页
        '/about': (context) => const AboutPage(),       // 关于页
      },
      // 兜底路由，拼写错了先给个提示页面
      onGenerateRoute: (settings) => MaterialPageRoute(builder: (ctx) {
        return Scaffold(
          body: Center(child: Text('未注册路由：${settings.name}')),
        );
      }),
    );
  }
}
