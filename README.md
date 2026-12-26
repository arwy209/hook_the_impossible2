# Hook the Impossible · R2 试玩版 0.4.0-rc.1

运行 Hook.exe，保留同目录的 Hook.pck。F11 全屏，Esc 暂停。存档与 R1 分开。
左键点水纹，漂沉后再按住左键。鱼外冲时松手，绕开礁石。Shift 强拉会扣鱼的血。
银梭上链后，往北走到下一片水域。F 选银梭当饵，等咬钩再提竿。破水后继续收，或者 X 松线，让它反扑。
按住左键挥钩，空格闪避。敌人收招露金环，靠近按住右键，往反方向拉，提示松手时松开右键。
I 换挂鱼，攻击一次耗 1 血。B 查本局装备。Tab 看海图。E 交易或打捞。1 用锚定敌。
普通水域可绕过，海主用空钩也能引出。破势后左键收服，或 E 跳过捕获直接领奖。四层后结算。

## 工程与回滚

Godot 4.7.2 打开 project.godot 按 F5。使用 Harbor 预设导出 Windows x64，发行目录附引擎许可、art/font/OFL.txt 和 LICENSES。R2 从 port.tscn 加载 helm.gd，run_home.gd 管理存档和地图，expedition.gd 处理航行和战斗。旧玩法和验证记录保留在 v0.3.0-rc.2。请分目录检出旧版，避免覆盖本地修改。

## 复测

```
godot --headless --script res://tests/r2checks.gd
godot --headless --script res://tests/controls.gd
godot --headless --script res://tests/r2run.gd
godot --headless --script res://tests/r2run.gd -- alt
godot --audio-driver Dummy --script res://tests/r2view.gd
```

r2checks 覆盖六海区各千张地图的连通性和 12 条机制断言。controls 模拟首航输入。r2run 用固定种子直接切换相邻房间及指定海区，按状态控制船、挥钩与收线，覆盖两种四层组合，不验证玩家解锁路线或全部菜单。r2view 布置画面并截图，不代表真人通关。其余旧测试服务 R1。

本次范围为 48 种常规鱼、6 位海主、隐藏船影、20 件装备和 4 名钓手。鱼按家族共用动作。局外保留图鉴、角色、委托和航线进度。世界变化以当局天气、视野和钩技为主。全部内容池、剧情分支、独立演出、平衡和全收集尚未验收。
