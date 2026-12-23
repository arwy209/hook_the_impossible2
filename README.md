# Hook the Impossible 2 · 拾潮港

Godot 4.7.2，导入 project.godot 后按 F5。当前为独立玩法原型。源码、配置、图形和测试从空项目建立。画面由 Godot 绘制，音效由程序合成。字体 Fusion Pixel 及许可见 art/font。

## 第一次出港

点「展开海图」，选免费芦苇湾。点击圆泡，鱼回游时按住左键，外冲时放开。B 返航，在渔市卖鱼或在工坊用鱼制作。点击潮报看当前线索。Esc 查看完整按键。F11 全屏，M 静音。

固定地点每次出发重新分布鱼种。记录两种鱼开红礁滩（5 金），换强韧竿开鸣雷岬（10 金），记录响雷鳗并取走月影开沉月海（16 金）。解锁永久，每航扣费。港内选址不扣钱。点位不互为线性前置。

尖浪标记危险水纹。破水后继续收鱼，或 X 松线让猎物加入战斗。WASD 移动，空格闪避，空竿按住左键迎击。敌人招式结束右键夺招，花 1 点潮能，钓获补 1 点。Q 施放，有两次，下一次夺取会覆盖。Tab 换鱼，战斗时 F 用掉，平静时 F 投向最近水纹当大饵。沉船留下一个漂流箱，原海域西南靠近后 E 回收。已有箱子时再次沉船会保留旧箱，损失新货。

仓库、图鉴、金币、船竿、工坊、猫和海况自动保存在 user://harbor_v1.cfg。航行不支持退出续航。成功返港才存鱼和赏金。外出时直接关闭窗口会损失随船货物。

## 维护

- src/harbor.gd 管存档、解锁、交易和配方，src/voyage.gd 管航程模拟。
- src/main.gd 管场景切换、港口和输入，src/coast.gd 与 src/sea_view.gd 管绘制，src/sounds.gd 管声音。
- tests/flow.gd 为无头规则回归，tests/views.gd 为桌面图形冒烟，测试均使用独立存档名。
- main 为可试玩线。后续重大更新用短期主题分支，验证后合入，里程碑保留标签。禁提交 .godot、个人存档、导出包和密钥。

## 复测

```sh
godot --headless --import
godot --headless --script res://tests/flow.gd
godot --audio-driver Dummy --script res://tests/views.gd
godot --headless --export-pack Harbor ../Harbor.pck
```

当前范围为四个独立海域、七类鱼获、三只猫、一个月影事件。暂无无缝大海图、完整剧情、复杂好感度、完整配乐或多章战役。
