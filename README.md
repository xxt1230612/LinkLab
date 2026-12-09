# 智舍联动 LinkLab

面向智能宿舍的自动化规则编排与模拟演练 App。用户调整温度、湿度、光照三个模拟传感器，创建/编辑启停自动化规则，运行“炎热午后”“潮湿夜晚”两组场景，观察四类设备的联动、执行顺序和冲突处理；规则、设备、环境与执行记录全部写入 RDB，退出重开可恢复。

## 开发环境

- DevEco Studio 5.0.5，HarmonyOS SDK API 17
- ArkTS / ArkUI Stage 模型
- 测试：@ohos/hypium 1.0.21
- 设备：HarmonyOS 5.0.5（API 17）模拟器，1260×2720

## 功能

- 3 项模拟环境：温度 0—45 °C、湿度 0—100 %、光照 0—1200 lux
- 4 类设备：照明灯、风扇、窗帘、加湿器，支持手动开关与档位/开度
- 5 条预置规则，其中“暗光照明”由光照和湿度两个条件共同决定
- 规则新增、编辑、启停、删除；优先级 1—99
- 冲突处理：数字越小优先级越高；同一设备已被高优先级规则占用时，低优先级动作跳过并记录原因
- 2 组场景：炎热午后（33 °C / 60 % / 800 lux）、潮湿夜晚（25 °C / 85 % / 50 lux）
- 每次演练记录触发规则、动作顺序、设备变化与冲突
- RDB 持久化：RuleItem、DeviceItem、EnvItem、RunLog

## 运行

1. 用 DevEco Studio 打开本目录，Sync。
2. 连接 API 17 模拟器，选择 entry 运行。

命令行构建（Windows，路径不能含中文）：

```powershell
$env:DEVECO_SDK_HOME='D:\deveco\DevEco Studio\sdk'
$env:JAVA_HOME='D:\deveco\DevEco Studio\jbr'
$env:NODE_HOME='D:\deveco\DevEco Studio\tools\node'
$env:HVIGOR_USER_HOME='D:\deveco\LinkLab\.hvigor_home'
$env:Path="D:\deveco\DevEco Studio\tools\node;D:\deveco\DevEco Studio\jbr\bin;$env:Path"
hvigorw --mode module -p product=default -p buildMode=debug assembleHap --no-daemon
```

## 测试

```powershell
hvigorw --mode module -p module=entry@ohosTest -p product=default -p buildMode=debug assembleHap --no-daemon
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap
hdc install -r entry/build/default/outputs/ohosTest/entry-ohosTest-unsigned.hap
hdc shell aa test -b com.example.linklab -m entry_test -s unittest OpenHarmonyTestRunner -w 120000
```

12 条设备端测试覆盖正常、边界、异常、双条件、优先级冲突、禁用规则与空规则；原始输出见 `docs/test-output.txt`。

## 运行录屏

[![点击播放运行录屏](https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/screenshots/01_hot.png)](https://github.com/xxt1230612/LinkLab/blob/master/docs/LinkLab-demo.mp4)

<video src="https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/LinkLab-demo.mp4" poster="https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/screenshots/01_hot.png" controls width="100%"></video>

> 若浏览器不支持内嵌播放，点击上方截图或 [直接打开录屏](https://github.com/xxt1230612/LinkLab/blob/master/docs/LinkLab-demo.mp4)。

## 截图

- `docs/screenshots/01_hot.png`：炎热午后，风扇 3、窗帘 80、冲突跳过
- `docs/screenshots/02_humid.png`：潮湿夜晚，加湿器 2
- `docs/screenshots/03_rules.png`：5 条规则与编辑器
- `docs/screenshots/04_restart.png`：退出重开后环境/设备/日志恢复
- `docs/screenshots/05_tests.png`：12 条测试全部通过
- `docs/screenshots/06_arch.png`：系统架构图
- `docs/LinkLab-demo.mp4`：30 秒真实运行录屏（模拟器）

## 目录

```
entry/src/main/ets/common/Models.ets       数据模型
entry/src/main/ets/common/RuleEngine.ets   规则校验、执行、冲突裁决
entry/src/main/ets/common/LinkStore.ets    RDB 持久化与默认数据
entry/src/main/ets/pages/Index.ets         控制台、规则与日志、编辑器
entry/src/ohosTest/ets/test/               12 条 Hypium 测试
docs/软件需求说明书.md                     需求、接口、数据、验收
```

## GitHub

GitHub 账号：`xxt1230612`；仓库地址：`https://github.com/xxt1230612/LinkLab`（已创建并推送）。当前目录可直接作为仓库根目录推送：

```bash
git init
git add .
git commit -m "feat: LinkLab smart dorm automation"
git branch -M main
git remote add origin <你的仓库地址>
git push -u origin main
```

> 远程仓库：https://github.com/xxt1230612/LinkLab ，默认分支 master。报告与学习通答案填写同一链接与账号。
