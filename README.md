# Hook the Impossible · R3 试玩版 0.5.0-rc.1

运行 Hook.exe。F11 全屏，Esc 暂停。第一次启动会把本机 R2 的存档复制到 R3 的独立档位，旧档保留。想重试首航可在航海档案选空档。
左键点水纹，漂沉后再按住左键。外冲松开，Shift 强拉会伤鱼。空格闪避。
I 鱼链。每次出击消耗 1 血，也能挡弹。F 喂饵。提竿消耗所选活鱼，血饵抛竿就扣血。吃同源饵的敌人多 8 血，钓起来后活鱼多 3 血和 3 攻。
破水后 X 放出猎物，或继续收线。战斗按住左键挥钩。看金环预览，按住右键反方向移动，听到锁定声后松开。B 看竿技和装备。
普通夺取消耗 1 潮，海主消耗 2 潮。Q 消耗 1 潮推开近身小怪并清弹。捕获危险鱼或每层首次空钩清场补 1 潮。
Tab 海图。E 交易或打捞。1 用锚定敌。海主破势后左键收服，或 E 跳过捕获直接领奖。
结算后去水族馆看新鱼，可指定下航追踪。金冠、三种海主和自己的倒影各解锁一款船体彩绘。

## 工程与回滚

Godot 4.7.2，打开 project.godot 按 F5。入口 port.tscn → helm.gd，run_home.gd 管理存档和地图，expedition.gd 处理航行和战斗，atelier.gd 管理像素图形。使用 Harbor 预设导出 Windows x64，发行目录附引擎许可、art/font/OFL.txt 和 LICENSES。R3 使用 tide_r3_*.save，保留 R2 的 expedition_*.save，显示设置共用。请分目录检出旧版 v0.4.0-rc.1。R3 的进度不会同步回 R2。

## 复测

```
godot --headless --script res://tests/r2checks.gd
godot --headless --script res://tests/r3checks.gd
godot --headless --script res://tests/controls.gd
godot --headless --script res://tests/r2run.gd
godot --headless --script res://tests/r2run.gd -- alt
godot --audio-driver Dummy --script res://tests/r3view.gd
godot --audio-driver Dummy --script res://tests/r3audio.gd
godot --audio-driver Dummy --script res://tests/perf.gd
```

[验证记录及测试边界](docs/R3-QA.md)。仅供内部试玩。
