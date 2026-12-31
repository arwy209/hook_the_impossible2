# Hook the Impossible · 小红书开发日常 01

我把鱼放了，鱼没放过我

辞职在家做钓鱼游戏，第一次发开发日常。

做松线这个动作的时候，我有点舍不得让鱼直接消失，就让它留在水里接着打我。

结果被它电了。

最气的是，这条鱼本来还不会放电。是我拿了只会放电的虾当鱼饵，给它喂会了。

现在每次钓到厉害的鱼，我都想拿它再钓一次，看看最后能喂出个什么东西来。

#独立游戏开发 #像素游戏 #钓鱼游戏 #肉鸽游戏 #开发日常

## 剪辑记录

以松线被电为开场，倒叙电虾作饵，随后比较夺电和挂鱼。血饵与后期构筑分镜展示，最后留给月影升起、失去照明与双钩。现场 UI 和受击由游戏生成。仅作开发演示，使用固定种子、跳房、预设后期装备与局部变速，不代表一次连续操作。

参考 [渔力全开片段一](https://www.tiktok.com/@dazed_games/video/7637085327659863319) 和 [片段二](https://www.tiktok.com/@dazed_games/video/7634488215180774678) 的可见画面。没有取用外部影音，节拍自行设计。人物比例观察 [Nexon 页面](https://maplestory.nexon.com/News/CashShop/652/660)。

在项目上级目录建立 take14 和 clipfx，使用图形模式 Godot --path VS-Glasswater --script res://tests/vs14_reel.gd 录制并保存输出为 show14.log。准备本地项目原声 music-144s-edafb86663c3.wav，clip_deps 下的 FFmpeg Windows 版（含 libass、libx264），Python 与 NumPy、微软雅黑，运行 python VS-Glasswater/tools/edit14.py。录制素材、音乐、导出视频未提交。封面取第 435 帧，裁切 180×240 左上角 (215,66)，最近邻放大六倍。
