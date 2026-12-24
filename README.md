# 拾潮港 · Hook the Impossible

Godot 4.7.2，Windows x64。R1 可通关开发版。完整设计见 [GDD-R1](docs/GDD-R1.md)。v0.2.0 是改造前的回退点，v0.3.0-rc.1 为本轮验证版本。项目目录打开 project.godot 后按 F5。使用对应的 Windows 模板和 Harbor 预设导出，附上引擎和 art/font 中的许可文件。

## 试玩

拾潮港 · Hook the Impossible  v0.3.0-rc.1  Windows x64  试玩版

解压后双击 Hook.exe。Hook.pck 请保留在同一目录。按 F11 切换全屏，Esc 中可设置按键、声音、辅助收线和显示。建议首轮用简中、键鼠和新档。旧档导入仍在验证。

第一航
1. 点击「第一次抛竿」。左键点船右边的水纹，先松开。等漂沉下，再按住左键。回游收线，外冲松开，避免张力触顶或鱼线绕礁。
2. WASD 行船，看金色浪口，向外驶过边缘。Tab 展开海图。到航标附近按 E 调查。在芦苇湾钓到两种鱼，即可解锁红礁滩。可先按 B 安全返港，留鱼做装备。
3. 遇到危险猎物，破水后继续收线可把它带上船。按 X 切线能马上腾手作战，猎物会留在场上反扑。空格闪避，按住左键挥钩。海主架势耗尽后记得再下钩收服。
4. I 查看鱼舱并选择挂鱼。平静时 F 挂活饵，战斗时 F 消耗选中的鱼。每钓起一条补一格潮能。敌人收招出现金环后靠近右键夺取，Q 施放。1、2 用工具，3 用自然能力。
5. Esc 可保存回标题。三个独立档案位。存档位于 %APPDATA%\Godot\app_userdata\hook_the_impossible2。请保留自己的旧档备份。

本版含主线结尾和隐藏遭遇。房间采用单屏，部分装备、演出、音效和英文文本仍在制作。引擎和字体许可随包附上。

## 游戏结构

港口留存图鉴、配方、装备和猫的好感。每航带两件以内的工具、最多两只预约的猫。开航时消耗口粮。通常从 8 点船体、1 格潮能、12 份饵和 8 格鱼舱开始。可借活饵改变猎物，也可把鱼留下作为战斗和返港资源。沉船后可回原海救捞。

六海各有十个连通水域。首次开放航行免费，此后标准票价依次为 0、5、10、16、22、30 金，另有救济与打捞。芦苇湾到星坠渊构成主线，沉月海的选择可跨航保留。六位海主全部捕获后开放风暴潮，三个不同海区取胜后重访平潮芦苇湾。图鉴计 48 种常规猎物、6 位海主和 1 个隐藏条目。

## 代码和回归

src/catalog.gd 管内容，atlas.gd 生成航路和地形，harbor.gd 管港口与存档，deck.gd 管航行与房间，voyage.gd 管鱼线与钩击，hunt_ai.gd 管敌人和技能。main.gd 管输入和界面，coast.gd、sea_view.gd 管绘制，words.gd 管英文，sounds.gd 管音频。

请用独立测试用户目录，避免测试改写本机的设置。以下命令使用 PowerShell，在项目根目录执行，godot 为已加入 PATH 的控制台程序。

```powershell
$env:APPDATA = Join-Path $env:TEMP ('hook-qa-' + [guid]::NewGuid())
godot --headless --import
foreach ($test in 'flow','controls','campaign','hunt','pressure','states','routes','passage') {
    godot --headless --script "res://tests/$test.gd" --quit-after 80
    if ($LASTEXITCODE -ne 0) { throw $test }
}
godot --audio-driver Dummy --script res://tests/views.gd
godot --audio-driver Dummy --script res://tests/perf.gd
```

## 验证记录和边界

- flow 3616 项、hunt 210 项、states 50 项通过。controls 模拟首航输入，pressure 验证冲撞造成伤害。campaign 使用相邻房间切换和自动操作，依次完成六海主、三次风暴和倒影。测试未测量真人时长。普通海主在自动策略下均未造成船体损失，需要复核难度。
- routes 检查六海各一万个种子的图连通、入口、追踪与活饵。passage 检查 10 种房间职责各 6 种地形参数，按 8 像素网格检查四向入口、钓点和两个月相的引导点。两者分开运行，未覆盖全部动态组合。
- RTX 5060 Laptop，1920×1080，六敌并额外每十帧发射十二枚弹体，逐帧恢复船体以保持压力。预热 60 帧后测 420 帧，中位 8.272 ms，P95 9.541 ms，最慢 14.496 ms。图形测试关闭音频输出。未做低端机、长时间、手柄和 4K 验收。
- 房间仍为单屏，12 种礁石布局带镜像。海主和鱼类共用部分动作，部分招式、环境联动、装备与分镜未逐条达到设计。18 个音乐与环境音资源已接入，短音效沿用项目已有素材与提示音，尚未完成独立混音验收。英文词条、存档迁移、异常断电、全收集和真人体验待进一步验证。部分进度依赖目录编号，后续改表须提供迁移。
