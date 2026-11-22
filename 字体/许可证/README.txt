字体来源与授权说明

1. 文件
   - 字体/NotoSansSC-VF.ttf：Noto Sans SC（可变字重），用于 zh_CN / zh_TW / en
   - 字体/NotoSansJP-VF.ttf：Noto Sans JP（可变字重），用于 ja；缺字时回退 Noto Sans SC
   两者均属 Noto Sans CJK 家族，取自 Windows 系统字体目录中的同名文件。

2. 授权
   SIL Open Font License 1.1（OFL），允许随软件打包、嵌入、再分发与商用；
   不得单独售卖字体文件本身，不得使用保留字体名 'Source' 发布修改版。
   许可证全文见同目录 OFL-1.1.txt。

3. 禁止
   Windows 自带的楷体、微软雅黑、宋体、黑体等系统字体
   不得放入本目录或发行包（系统授权不允许随游戏分发）。

4. 代码入口
   全局/提示弹幕.gd 的 get_kai_ti_font()：按当前语言加载上述字体，缺失时才回退系统楷体（仅开发期兜底）。