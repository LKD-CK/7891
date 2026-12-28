# MoveSim

移动模拟器 Godot 4.3 安卓 FPS:键鼠绑定/触摸/视角摇晃/手模动画/背包。

- scripts/main.gd 全部游戏逻辑单文件
- addons/gloot 背包系统插件本体:GLoot v2.4.13 © Peter Kish,MIT 许可证(全文见 addons/gloot/LICENSE);6×7 网格占格/旋转/堆叠/转移/序列化走 GLoot InventoryGridStacked
- 模型/音频/图标等二进制素材未入库(体积与许可),本地工程有完整素材
- 当前版本 0.1.23(应用名:黑域·先行2,包名 com.lk.movesim2,独立 App,不覆盖旧版 com.lk.movesim 0.1.20)
- 阵容:HK416(原红点,镜内黑环变薄)/SCAR-H(全息红点)/AK-47(机瞄)+M9 刀;600rpm/20发 SCAR-H 后坐力介于 HK416 与 AK 之间
- 背包:B 键/触摸背包按钮开关,拖拽整理/旋转/堆叠合并/详情/丢弃拾取,随存档保存;搜索与改枪未做
- 枪械与机器人手模来自 Project A2B FPS Gun Pack 免费 Core Pack:可用于个人/商业项目、可修改、无需署名,不可转售/再分发资产本身;资产二进制未入库
- export_presets.cfg 签名密码已清空,本地导出需自行填回
