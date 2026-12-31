# MoveSim

移动模拟器 Godot 4.3 安卓 FPS:键鼠绑定/触摸/视角摇晃/手模动画/背包。

- scripts/main.gd 全部游戏逻辑单文件
- addons/gloot 背包系统插件本体:GLoot v2.4.13 © Peter Kish,MIT 许可证(全文见 addons/gloot/LICENSE);6×7 网格占格/旋转/堆叠/转移/序列化走 GLoot InventoryGridStacked
- 模型/音频/图标等二进制素材未入库(体积与许可),本地工程有完整素材
- 当前版本 0.1.26(应用名:黑域·先行2,包名 com.lk.movesim2,独立 App,不覆盖旧版 com.lk.movesim 0.1.20)
- 阵容:HK416(原创改装:Vanguard 机匣+A2B marksman 长枪管/quad 四联弹匣/vertical 前握把,红点默认,800rpm/40发)/MK416(原 Vanguard 改名,id 不变)/SCAR-H/AK-47+M9 刀;改枪瞄具版:每把枪可换 A2B 全部 16 种瞄具(红点/全息/reflex/筒式/微型/三种开放机瞄/棱镜2x/紧凑2x/侦察2.5x/ACOG4x/猎用6x/狙击8x/测距12x/靶用12x)或无瞄具机瞄,每枪独立保存;倍镜开镜镜内放大+分划
- 背包:B 键/触摸背包按钮开关,拖拽整理/旋转/堆叠合并/详情/丢弃,随存档保存;掉落物不自动拾取,靠近出现拾取(F)/查看全部(G)按钮;改枪入口 T 键/触摸图标;搜索未做
- 枪械与机器人手模来自 Project A2B FPS Gun Pack 免费 Core Pack:可用于个人/商业项目、可修改、无需署名,不可转售/再分发资产本身;资产二进制未入库
- export_presets.cfg 签名密码已清空,本地导出需自行填回

- 0.1.26:人物手模「防毒面具士兵」© 天幻117(模之屋,允许开源使用)截取双臂第一人称化,设置可切换机器人手;模型二进制未入库
