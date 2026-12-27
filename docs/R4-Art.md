# R4 · 芦苇湾像素生产验证

项目基线 754a628。按 STD-ART-001 做首轮可编辑资产和实机检查。方向待美术评审。本轮没有更改钓鱼奖励、掉落或局外成长。第一海域新增两处岸角阻挡，旧位置能往外航行。常规航海直接使用新猫与船，标题页提供可重复的独立场景。

## 试玩与验收

- F6 银梭。看橘斑、卷尾、围巾和前爪是否在正常距离可辨。左键抛，漂沉后再按，发力时观察爪、眼和身体。向两侧移动，对比鱼竿朝向和船尾水花。
- F7 预装虾饵。钓到盾蟹，出水按 X 放掉，看甲壳和电纹是否一起留下。等攻击后的空档右键拉取，观察效果沿线回到竿上。遮住底部提示再看一次，记录第一处认不出的变化。
- F8 芦甲将。左键抛竿。看哪只钳会先夹，能否在地面提示出现前判断方向。F9 或 Esc 退出试航。正式开局仍使用正常存档。
- 已确认的问题边界。密集时能力图标与角色可能重叠，蟹钳转动由引擎旋转部件，斜角仍可能有阶梯跳动。港口小图、后续海域、其他鱼、全套 UI 尚未统一。不据此批准批量生产。

## 画法与来源

角色的三处辨识点是单边额斑、卷尾和迎风红巾。缩小先看轮廓，暖色集中给角色和攻击，水面中部保留大色块。蟹用左右钳开合和低重心横移表达威胁，不在壳上堆叠珊瑚或宝石。水深、岸线、风车、沉船和尾迹由 Godot 组合绘制。参考 [PixelJoint 像素簇](https://pixeljoint.com/forum/forum_posts.asp?TID=11299)、[Pedro Medeiros 明暗](https://saint11.art/pixel_art_articles/article4/)、[调色](https://saint11.art/pixel_art_articles/article6/)、[动画](https://saint11.art/pixel_art_articles/article3/)、[Yacht Club Games 美术制作](https://www.yachtclubgames.com/blog/the-art-of-the-game/)。没有使用参考游戏贴图。

AI 辅助创作。用 Lua 逐格定义索引色像素、图层与帧，在 Aseprite 1.3.18.7 生成原创母版。未使用之前的生成图作底图。没有外购素材包。项目内部使用，发行前复核平台披露、许可证及相似性。字体和引擎沿用原许可。

## 如何改图

1. 修改 art_source/aseprite 下同名母版。不要在 PNG 上改。tools/draft_estuary.lua 是初版绘制记录，重新执行会覆盖母版。先提交手改稿。
2. ch_skiff_cat 为 32×32。自底往上为尾巴、身体、耳与额斑、表情、围巾、前爪。watch 1–4 帧各 320、160、260、80 ms，brace 5–8 帧各 100、120、160、100 ms。朝右时船心为原点，猫中心 (-4,-16)，握点 (6,-11)，发力上移两格。改时长须同步 src/estuary_pixels.gd 的 WATCH 和 BRACE 及循环长度。
3. 在项目根目录执行 `./tools/export_estuary.ps1 -Aseprite 'D:\steam\steamapps\common\Aseprite\Aseprite.exe'`，再用 Godot 4.7.2 导入。核对 art_source/export_presets/ch_skiff_cat.json。默认单帧中心锚点，按需水平翻转，原生 1 倍，标题主角 4 倍。透明或全实，最近邻，禁用 mipmap。新增 ID 需登记并追加预加载。
4. 用独立 APPDATA 运行 `godot --script res://tests/r4check.gd --fixed-fps 30`。测试有截图，应使用图形渲染。脚本会人为摆位、设定敌人状态以复现攻击和夺取，不用于评估自然难度。

## 验收记录

A 文件。28 份母版与同名 PNG，逐张通过硬透明检查，猫图集 256×32。B 视觉。已检查放大帧及原尺寸截图，握点已复调。C 引擎。640×360，Windows 导出启动通过。D 场景。R4 脚本 60 项通过，包含旧存档岸角脱困、四个出口、试航退出不落档。E 玩法。R3 回归 486 项和 controls 输入脚本通过，主观可读性待盲测。RTX 5060 Laptop，OpenGL，1920×1080，6 敌人与每 10 帧 12 发弹，420 个采样帧，中位 8.328 ms，P95 9.014 ms，最大 11.401 ms。仅代表本机该场景。

## 资产登记

ID 对应 art_source/aseprite/{ID}.aseprite 和 assets/art/estuary/{ID}.png。下表为导出整张尺寸。除猫外为单帧部件，组合、位移和镜像见 src/estuary.gd 与 src/sea_view.gd。源文件与导出图随同一 Git 提交追踪。

| ID | px | 用途 |
|---|---|---|
|bobbin|14x9|线轴标记|
|buoy|8x6|浮标|
|ch_skiff_cat|256x32|猫船长|
|crate|10x10|货箱|
|fin|14x9|鱼鳍|
|float|7x8|浮漂|
|fork|9x8|叉形部件|
|grass|16x6|草|
|gull|7x3|海鸥|
|heart|10x9|生命|
|hull|47x18|船体|
|jaw|31x10|下钳|
|keel|29x28|蟹甲|
|kelp|11x6|海带|
|mussel|6x4|贝壳|
|needle|32x9|针鱼|
|pinch|31x14|上钳|
|post|9x11|木桩|
|prawn|30x15|虾|
|reed|20x14|芦苇|
|rock|31x17|礁石|
|shad|20x6|水下鱼影|
|shell|11x9|贝形格|
|shield|33x14|盾蟹|
|spool|8x7|绞盘|
|star|7x6|海星|
|swift|30x13|银梭|
|whale|31x14|鲸|
