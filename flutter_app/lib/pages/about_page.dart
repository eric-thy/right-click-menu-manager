import 'package:flutter/material.dart' hide Text;
import '../widgets/localized_text.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../theme.dart';
import '../update_service.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'settings_page.dart';

class AboutPage extends StatelessWidget {
  AboutPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final update = state.availableUpdate;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _BackButton(
                    onTap: () => state.selectSection(NavSection.dashboard),
                  ),
                  SizedBox(width: 13),
                  Text(
                    '关于',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      padding: EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Image.asset('assets/app.png', fit: BoxFit.contain),
                    ),
                    SizedBox(height: 12),
                    Text(
                      appName,
                      style: TextStyle(
                        fontSize: 21,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.4,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 9),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            'v$appVersion',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 7),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardMuted,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            appLicense,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Windows 11 右键菜单管理工具，\n简单、可逆、无广告。',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.65,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 14),
                    PressableScale(
                      child: OutlinedButton.icon(
                        onPressed: state.checkingUpdate
                            ? null
                            : () => _checkUpdate(context),
                        icon: state.checkingUpdate
                            ? SizedBox(
                                width: 15,
                                height: 15,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(Icons.refresh_rounded, size: 16),
                        label:
                            Text(state.checkingUpdate ? '正在检查…' : '检查更新'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    if (update != null) ...[
                      SizedBox(height: 9),
                      GestureDetector(
                        onTap: () => _showUpdate(context, update),
                        child: Text(
                          '发现新版本 ${update.tag}，查看详情',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 20),
              SectionLabel('更新'),
              SurfaceCard(
                padding: EdgeInsets.all(6),
                child: Column(
                  children: [
                    _AboutRow(
                      icon: Icons.history_toggle_off_rounded,
                      iconColor: AppColors.accent,
                      iconBackground: AppColors.accentSoft,
                      title: '自动检查更新',
                      subtitle: '启动时在后台检查 GitHub 发布页',
                      trailing: Transform.scale(
                        scale: 0.82,
                        child: Switch(
                          value: state.settings.autoCheckUpdates,
                          onChanged: state.setAutoCheckUpdates,
                        ),
                      ),
                    ),
                    Divider(height: 1, indent: 54, endIndent: 12),
                    _AboutRow(
                      icon: Icons.alt_route_rounded,
                      iconColor: AppColors.purple,
                      iconBackground: AppColors.purpleSoft,
                      title: '更新渠道',
                      subtitle: '正式版只包含稳定发布',
                      trailing: PopupMenuButton<String>(
                        initialValue: state.settings.updateChannel,
                        onSelected: state.setUpdateChannel,
                        position: PopupMenuPosition.under,
                        color: AppColors.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: AppColors.border),
                        ),
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'stable', child: Text('正式版')),
                          PopupMenuItem(value: 'preview', child: Text('预览版')),
                        ],
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.settings.updateChannel == 'preview'
                                  ? '预览版'
                                  : '正式版',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(
                              Icons.unfold_more_rounded,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18),
              SectionLabel('更多'),
              SurfaceCard(
                padding: EdgeInsets.all(6),
                child: Column(
                  children: [
                    _LinkRow(
                      icon: Icons.code_rounded,
                      color: AppColors.accent,
                      background: AppColors.accentSoft,
                      title: '项目主页',
                      subtitle: repoUrl,
                      onTap: () => state.openExternal(repoUrl),
                    ),
                    Divider(height: 1, indent: 54, endIndent: 12),
                    _LinkRow(
                      icon: Icons.bug_report_outlined,
                      color: AppColors.amber,
                      background: AppColors.amberSoft,
                      title: '问题反馈',
                      subtitle: '提交 issue 或功能建议',
                      onTap: () => state.openExternal(issuesUrl),
                    ),
                    Divider(height: 1, indent: 54, endIndent: 12),
                    _LinkRow(
                      icon: Icons.verified_user_outlined,
                      color: AppColors.green,
                      background: AppColors.greenSoft,
                      title: '代码签名策略',
                      subtitle: 'SignPath Foundation 开源签名',
                      onTap: () => state.openExternal(codeSigningUrl),
                    ),
                    Divider(height: 1, indent: 54, endIndent: 12),
                    _LinkRow(
                      icon: Icons.privacy_tip_outlined,
                      color: AppColors.teal,
                      background: AppColors.tealSoft,
                      title: '隐私政策',
                      subtitle: '本地运行，不收集个人数据',
                      onTap: () => state.openExternal(privacyUrl),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18),
              Center(
                child: Text(
                  '$appName  ·  Windows  ·  $appLicense',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              SizedBox(height: 5),
              Center(
                child: Text(
                  '本工具不是 Microsoft 官方产品。',
                  style: TextStyle(fontSize: 9.5, color: AppColors.textTertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkUpdate(BuildContext context) async {
    await state.checkUpdates();
    if (!context.mounted) return;
    final update = state.availableUpdate;
    if (update != null) {
      await _showUpdate(context, update);
    }
  }

  Future<void> _showUpdate(BuildContext context, UpdateInfo info) async {
    await showDialog<void>(
      context: context,
      builder: (context) => UpdateAvailableDialog(
        state: state,
        info: info,
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.93,
      child: Material(
        color: AppColors.card,
        shape: CircleBorder(
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: CircleBorder(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 17,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  _AboutRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(13, 11, 12, 11),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  _LinkRow({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.985,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: AppColors.cardMuted,
          child: Padding(
            padding: EdgeInsets.fromLTRB(13, 10, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 31,
                  height: 31,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
