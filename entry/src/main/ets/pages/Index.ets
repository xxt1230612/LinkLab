import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AutomationRule, Condition, DeviceId, DeviceState, EnvKey, EnvState, RunRecord } from '../common/Models';
import { actionText, conditionText, runRules, validateRule } from '../common/RuleEngine';
import { addLog, clearLogs, defaultDevices, deleteRule, loadSnapshot, reloadLogs, saveDevices, saveEnv, saveRule } from '../common/LinkStore';

class ScenePreset {
  name: string;
  temperature: number;
  humidity: number;
  light: number;
  constructor(name: string, temperature: number, humidity: number, light: number) {
    this.name = name; this.temperature = temperature; this.humidity = humidity; this.light = light;
  }
}

@Entry
@Component
struct Index {
  @State private env: EnvState = { temperature: 26, humidity: 55, light: 300 };
  @State private dTemp: number = 26;
  @State private dHum: number = 55;
  @State private dLight: number = 300;
  @State private devices: DeviceState[] = [];
  @State private rules: AutomationRule[] = [];
  @State private logs: RunRecord[] = [];
  @State private tab: number = 0;
  @State private busy: boolean = false;
  @State private lastScene: string = '尚未运行';
  @State private lastSummary: string = '调整环境后点击“运行当前环境”';
  @State private lastDetail: string = '';
  @State private conflicts: string = '';
  @State private showEditor: boolean = false;
  @State private draftName: string = '';
  @State private draftPriority: number = 50;
  @State private draftEnabled: boolean = true;
  @State private draftRuleId: string = '';
  @State private draftKey: string = 'temperature';
  @State private draftOp: string = '>';
  @State private draftValue: number = 28;
  @State private draftDevice: string = 'fan';
  @State private draftOn: boolean = true;
  @State private draftLevel: number = 2;
  private keepSecond: Condition | undefined = undefined;
  private isNew: boolean = true;
  private readonly scenes: ScenePreset[] = [
    new ScenePreset('炎热午后', 33, 60, 800),
    new ScenePreset('潮湿夜晚', 25, 85, 50)
  ];

  aboutToAppear(): void { this.reload(); }

  private async reload(): Promise<void> {
    try {
      const snap = await loadSnapshot(getContext(this) as common.UIAbilityContext);
      this.rules = snap.rules; this.devices = snap.devices; this.env = snap.env; this.logs = snap.logs;
      this.dTemp = snap.env.temperature; this.dHum = snap.env.humidity; this.dLight = snap.env.light;
    } catch (error) { promptAction.showToast({ message: `读取失败：${(error as Error).message}` }); }
  }

  private async persistEnv(): Promise<void> {
    try { await saveEnv(getContext(this) as common.UIAbilityContext, this.env); }
    catch (error) { promptAction.showToast({ message: '环境保存失败' }); }
  }

  private updateEnv(key: string, value: number): void {
    this.env = { temperature: key === 'temperature' ? value : this.env.temperature,
      humidity: key === 'humidity' ? value : this.env.humidity,
      light: key === 'light' ? value : this.env.light };
    this.dTemp = value === undefined ? this.dTemp : (key === 'temperature' ? value : this.dTemp);
    this.dHum = key === 'humidity' ? value : this.dHum;
    this.dLight = key === 'light' ? value : this.dLight;
    this.dTemp = key === 'temperature' ? value : this.dTemp;
    this.dHum = key === 'humidity' ? value : this.dHum;
    this.dLight = key === 'light' ? value : this.dLight;
    this.persistEnv();
  }

  private async simulate(scene: string, envOverride?: EnvState, resetDevices: boolean = false): Promise<void> {
    if (this.busy) { return; }
    this.busy = true;
    try {
      const currentEnv: EnvState = envOverride ?? this.env;
      const baseDevices: DeviceState[] = resetDevices ? defaultDevices() : this.devices;
      const result = runRules(this.rules, currentEnv, baseDevices);
      this.devices = result.devices;
      this.lastScene = scene;
      this.lastSummary = `触发 ${result.triggered.length} 条规则，执行 ${result.events.length} 个动作，冲突 ${result.conflicts.length} 个`;
      this.lastDetail = result.events.map((event) => `${event.order}. ${event.text}`).join('\n');
      this.conflicts = result.conflicts.join('\n');
      await saveDevices(getContext(this) as common.UIAbilityContext, this.devices);
      await saveEnv(getContext(this) as common.UIAbilityContext, currentEnv);
      await addLog(getContext(this) as common.UIAbilityContext, scene, this.lastSummary,
        `${this.lastDetail}\n${this.conflicts}`.trim());
      this.logs = await reloadLogs(getContext(this) as common.UIAbilityContext);
      promptAction.showToast({ message: `演练完成：${result.events.length} 个动作` });
    } catch (error) { promptAction.showToast({ message: (error as Error).message }); }
    finally { this.busy = false; }
  }

  private applyScene(scene: ScenePreset): void {
    const nextEnv: EnvState = { temperature: scene.temperature, humidity: scene.humidity, light: scene.light };
    this.env = nextEnv;
    this.dTemp = nextEnv.temperature; this.dHum = nextEnv.humidity; this.dLight = nextEnv.light;
    this.persistEnv();
    this.simulate(scene.name, nextEnv, true);
  }

  private async toggleDevice(id: string, on: boolean): Promise<void> {
    this.devices = this.devices.map((device: DeviceState) => device.id === id
      ? { id: device.id, name: device.name, icon: device.icon, on: on, level: on ? (device.level > 0 ? device.level : 1) : 0 }
      : device);
    await saveDevices(getContext(this) as common.UIAbilityContext, this.devices);
  }

  private async changeLevel(id: string, delta: number): Promise<void> {
    this.devices = this.devices.map((device: DeviceState) => device.id === id
      ? { id: device.id, name: device.name, icon: device.icon, on: true,
          level: Math.max(1, Math.min(100, device.level + delta)) }
      : device);
    await saveDevices(getContext(this) as common.UIAbilityContext, this.devices);
  }

  private async toggleRule(rule: AutomationRule, enabled: boolean): Promise<void> {
    const next: AutomationRule = { id: rule.id, name: rule.name, enabled: enabled, priority: rule.priority,
      conditions: rule.conditions, actions: rule.actions };
    this.rules = this.rules.map((item: AutomationRule) => item.id === rule.id ? next : item);
    await saveRule(getContext(this) as common.UIAbilityContext, next);
  }

  private openEditor(rule?: AutomationRule): void {
    if (rule === undefined) {
      this.isNew = true; this.keepSecond = undefined;
      this.draftRuleId = `r_${Date.now()}`; this.draftName = '自定义联动'; this.draftPriority = 60;
      this.draftEnabled = true; this.draftKey = 'temperature'; this.draftOp = '>'; this.draftValue = 30;
      this.draftDevice = 'light'; this.draftOn = true; this.draftLevel = 50;
    } else {
      this.isNew = false; this.draftRuleId = rule.id; this.draftName = rule.name;
      this.draftPriority = rule.priority; this.draftEnabled = rule.enabled;
      this.draftKey = rule.conditions[0].key; this.draftOp = rule.conditions[0].op; this.draftValue = rule.conditions[0].value;
      this.keepSecond = rule.conditions.length > 1 ? rule.conditions[1] : undefined;
      this.draftDevice = rule.actions[0].deviceId; this.draftOn = rule.actions[0].on; this.draftLevel = rule.actions[0].level;
    }
    this.showEditor = true;
  }

  private async saveDraft(): Promise<void> {
    try {
      const conditions: Condition[] = [{ key: this.draftKey as EnvKey, op: this.draftOp, value: this.draftValue }];
      if (this.keepSecond !== undefined) { conditions.push(this.keepSecond); }
      const rule: AutomationRule = {
        id: this.draftRuleId, name: this.draftName, enabled: this.draftEnabled, priority: this.draftPriority,
        conditions: conditions, actions: [{ deviceId: this.draftDevice as DeviceId, on: this.draftOn, level: this.draftLevel }]
      };
      validateRule(rule);
      await saveRule(getContext(this) as common.UIAbilityContext, rule);
      this.showEditor = false;
      await this.reload();
      promptAction.showToast({ message: '规则已保存' });
    } catch (error) { promptAction.showToast({ message: (error as Error).message }); }
  }

  private async removeDraft(): Promise<void> {
    if (this.isNew) { this.showEditor = false; return; }
    await deleteRule(getContext(this) as common.UIAbilityContext, this.draftRuleId);
    this.showEditor = false;
    await this.reload();
    promptAction.showToast({ message: '规则已删除' });
  }

  @Builder
  sectionTitle(title: string, hint: string) {
    Column({ space: 3 }) {
      Text(title).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1E3A3F');
      Text(hint).fontSize(11).fontColor('#70858A');
    }.alignItems(HorizontalAlign.Start).width('100%');
  }

  @Builder
  envCard() {
    Column({ space: 12 }) {
      this.sectionTitle('模拟环境', '滑动调整传感器读数，规则按当前值重新计算');
      Column({ space: 4 }) {
        Row() { Text('温度').fontSize(14).fontColor('#345A60'); Blank(); Text(`${this.dTemp} °C`).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F6F6B'); }.width('100%');
        Slider({ value: this.dTemp, min: 0, max: 45, step: 1 }).selectedColor('#2F7D77').trackColor('#DCEAE7').width('100%')
          .onChange((v: number) => { this.updateEnv('temperature', Math.round(v)); });
      }.width('100%');
      Column({ space: 4 }) {
        Row() { Text('湿度').fontSize(14).fontColor('#345A60'); Blank(); Text(`${this.dHum} %`).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F6F6B'); }.width('100%');
        Slider({ value: this.dHum, min: 0, max: 100, step: 1 }).selectedColor('#2F7D77').trackColor('#DCEAE7').width('100%')
          .onChange((v: number) => { this.updateEnv('humidity', Math.round(v)); });
      }.width('100%');
      Column({ space: 4 }) {
        Row() { Text('光照').fontSize(14).fontColor('#345A60'); Blank(); Text(`${this.dLight} lux`).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#1F6F6B'); }.width('100%');
        Slider({ value: this.dLight, min: 0, max: 1200, step: 1 }).selectedColor('#2F7D77').trackColor('#DCEAE7').width('100%')
          .onChange((v: number) => { this.updateEnv('light', Math.round(v)); });
      }.width('100%');
    }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(20);
  }

  @Builder
  sceneCard() {
    Column({ space: 12 }) {
      this.sectionTitle('场景演练', '一键载入两组环境并执行规则，记录执行顺序与冲突');
      Row({ space: 10 }) {
        Button('炎热午后').layoutWeight(1).height(40).backgroundColor('#E8F1EE').fontColor('#23645F')
          .enabled(!this.busy).onClick(() => { this.applyScene(this.scenes[0]); });
        Button('潮湿夜晚').layoutWeight(1).height(40).backgroundColor('#E7EEF8').fontColor('#315A86')
          .enabled(!this.busy).onClick(() => { this.applyScene(this.scenes[1]); });
      }.width('100%');
      Button(this.busy ? '运行中...' : '运行当前环境').width('100%').height(42).backgroundColor('#2F7D77')
        .enabled(!this.busy).onClick(() => { this.simulate('手动环境'); });
    }.width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(20);
  }

  @Builder
  deviceCard(device: DeviceState) {
    Column({ space: 8 }) {
      Row() {
        Text(device.icon).fontSize(28);
        Blank();
        Text(device.on ? '运行' : '关闭').fontSize(11).fontColor(device.on ? '#2F7D77' : '#8A9A9E')
          .padding({ left: 7, right: 7, top: 3, bottom: 3 }).backgroundColor(device.on ? '#E4F2EE' : '#EFF3F4')
          .borderRadius(8);
      }.width('100%');
      Text(device.name).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#1E3A3F');
      Row({ space: 8 }) {
        Toggle({ type: ToggleType.Switch, isOn: device.on }).selectedColor('#2F7D77')
          .onChange((on: boolean) => { this.toggleDevice(device.id, on); });
        Blank();
        if (device.on) {
          Button('−').width(28).height(28).padding(0).fontSize(16).backgroundColor('#E8F1EE')
            .fontColor('#23645F').onClick(() => { this.changeLevel(device.id, -10); });
          Text(device.level.toString()).fontSize(12).fontColor('#345A60');
          Button('+').width(28).height(28).padding(0).fontSize(16).backgroundColor('#E8F1EE')
            .fontColor('#23645F').onClick(() => { this.changeLevel(device.id, 10); });
        }
      }.width('100%');
    }.width('48%').padding(12).backgroundColor('#FFFFFF').borderRadius(16).margin({ bottom: 10 });
  }

  @Builder
  devicesSection() {
    Column({ space: 6 }) {
      this.sectionTitle('设备状态', '4 类设备可手动控制，自动规则会覆盖手动结果');
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.devices, (device: DeviceState) => { this.deviceCard(device); },
          (device: DeviceState) => `${device.id}_${device.on}_${device.level}`);
      }.width('100%');
    }.width('100%');
  }

  @Builder
  resultCard() {
    Column({ space: 8 }) {
      Row() { Text('最近一次演练').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1E3A3F'); Blank();
        Text(this.lastScene).fontSize(11).fontColor('#70858A'); }
      .width('100%');
      Text(this.lastSummary).fontSize(12).fontColor('#345A60');
      if (this.lastDetail.length > 0) {
        Text(this.lastDetail).fontSize(11).fontColor('#4A6A6E').lineHeight(18);
      }
      if (this.conflicts.length > 0) {
        Text(`冲突处理：${this.conflicts}`).fontSize(11).fontColor('#B45F36').lineHeight(18);
      }
    }.width('100%').padding(14).backgroundColor('#FFFFFF').borderRadius(18).alignItems(HorizontalAlign.Start);
  }

  @Builder
  ruleRow(rule: AutomationRule) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(rule.name).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#1E3A3F').layoutWeight(1);
        Text(`P${rule.priority}`).fontSize(11).fontColor('#2F7D77').padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .backgroundColor('#E4F2EE').borderRadius(8);
        Toggle({ type: ToggleType.Switch, isOn: rule.enabled }).selectedColor('#2F7D77')
          .onChange((on: boolean) => { this.toggleRule(rule, on); });
      }.width('100%');
      Text(rule.conditions.map((condition: Condition) => conditionText(condition)).join(' 且 '))
        .fontSize(11).fontColor('#70858A');
      Text(`→ ${rule.actions.map((action) => actionText(action)).join('，')}`).fontSize(11).fontColor('#4A6A6E');
    }.width('100%').padding(13).backgroundColor('#FFFFFF').borderRadius(14)
    .onClick(() => { this.openEditor(rule); });
  }

  @Builder
  logsSection() {
    Column({ space: 10 }) {
      Row() {
        this.sectionTitle('执行记录', '最近 8 次演练，包含触发、动作顺序和冲突');
        Blank();
        Button('清空').fontSize(11).height(28).backgroundColor(Color.Transparent).fontColor('#9A6A4A')
          .onClick(async () => { await clearLogs(getContext(this) as common.UIAbilityContext); this.logs = []; });
      }.width('100%');
      if (this.logs.length === 0) {
        Text('暂无记录').fontSize(12).fontColor('#8A9A9E');
      }
      ForEach(this.logs.slice(0, 4), (log: RunRecord) => {
        Column({ space: 4 }) {
          Row() { Text(log.scene).fontSize(12).fontWeight(FontWeight.Medium).fontColor('#2F7D77'); Blank(); Text(log.time).fontSize(10).fontColor('#8A9A9E'); }
          .width('100%');
          Text(log.summary).fontSize(11).fontColor('#4A6A6E');
          if (log.detail.length > 0) { Text(log.detail).fontSize(10).fontColor('#70858A').maxLines(4).textOverflow({ overflow: TextOverflow.Ellipsis }); }
        }.width('100%').padding(10).backgroundColor('#F7FAF9').borderRadius(10);
      }, (log: RunRecord) => log.id.toString());
    }.width('100%').alignItems(HorizontalAlign.Start);
  }

  @Builder
  rulesPage() {
    Column({ space: 12 }) {
      Row() {
        this.sectionTitle('规则编排', '数字越小优先级越高；同设备冲突时高优先级保留');
        Blank();
        Button('新增').fontSize(12).height(32).backgroundColor('#2F7D77').onClick(() => { this.openEditor(); });
      }.width('100%');
      ForEach(this.rules, (rule: AutomationRule) => { this.ruleRow(rule); }, (rule: AutomationRule) => `${rule.id}_${rule.enabled}_${rule.priority}`);
      this.logsSection();
    }.width('100%');
  }

  @Builder
  editorSheet() {
    Scroll() {
      Column({ space: 12 }) {
        Row() { Text(this.isNew ? '新增规则' : '编辑规则').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1E3A3F'); Blank();
          Button('完成').fontSize(12).height(30).backgroundColor(Color.Transparent).fontColor('#2F7D77')
            .onClick(() => { this.showEditor = false; }); }
        .width('100%');
        TextInput({ placeholder: '规则名称', text: this.draftName }).height(42).backgroundColor('#F2F6F5')
          .onChange((v: string) => { this.draftName = v; });
        Row({ space: 8 }) {
          Text('优先级').fontSize(13).fontColor('#345A60').layoutWeight(1);
          Button('−').width(30).height(30).padding(0).backgroundColor('#E8F1EE').fontColor('#23645F')
            .onClick(() => { this.draftPriority = Math.max(1, this.draftPriority - 1); });
          Text(this.draftPriority.toString()).fontSize(14);
          Button('+').width(30).height(30).padding(0).backgroundColor('#E8F1EE').fontColor('#23645F')
            .onClick(() => { this.draftPriority = Math.min(99, this.draftPriority + 1); });
          Toggle({ type: ToggleType.Switch, isOn: this.draftEnabled }).selectedColor('#2F7D77')
            .onChange((v: boolean) => { this.draftEnabled = v; });
        }.width('100%');
        Text('条件').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#345A60');
        Row({ space: 6 }) {
          ForEach(['temperature', 'humidity', 'light'], (key: string) => {
            Button(key === 'temperature' ? '温度' : (key === 'humidity' ? '湿度' : '光照'))
              .fontSize(11).height(32).layoutWeight(1)
              .backgroundColor(this.draftKey === key ? '#2F7D77' : '#E8F1EE')
              .fontColor(this.draftKey === key ? '#FFFFFF' : '#23645F')
              .onClick(() => { this.draftKey = key; });
          }, (key: string) => key);
        }.width('100%');
        Row({ space: 6 }) {
          ForEach(['>', '>=', '<', '<='], (op: string) => {
            Button(op).fontSize(12).height(32).layoutWeight(1)
              .backgroundColor(this.draftOp === op ? '#2F7D77' : '#E8F1EE')
              .fontColor(this.draftOp === op ? '#FFFFFF' : '#23645F')
              .onClick(() => { this.draftOp = op; });
          }, (op: string) => op);
          Button('−').width(30).height(30).padding(0).backgroundColor('#F1EDE7').fontColor('#7A5A3F')
            .onClick(() => { this.draftValue = Math.max(0, this.draftValue - 1); });
          Text(this.draftValue.toString()).fontSize(13).width(36).textAlign(TextAlign.Center);
          Button('+').width(30).height(30).padding(0).backgroundColor('#F1EDE7').fontColor('#7A5A3F')
            .onClick(() => { this.draftValue = Math.min(2000, this.draftValue + 1); });
        }.width('100%');
        if (this.keepSecond !== undefined) {
          Text(`该规则还保留第 2 个条件：${conditionText(this.keepSecond)}`).fontSize(11).fontColor('#9A6A4A');
        }
        Text('动作').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#345A60');
        Row({ space: 6 }) {
          ForEach(['light', 'fan', 'curtain', 'humidifier'], (id: string) => {
            Button(id === 'light' ? '照明' : (id === 'fan' ? '风扇' : (id === 'curtain' ? '窗帘' : '加湿')))
              .fontSize(11).height(32).layoutWeight(1)
              .backgroundColor(this.draftDevice === id ? '#2F7D77' : '#E8F1EE')
              .fontColor(this.draftDevice === id ? '#FFFFFF' : '#23645F')
              .onClick(() => { this.draftDevice = id; });
          }, (id: string) => id);
        }.width('100%');
        Row({ space: 10 }) {
          Text('开启').fontSize(12).fontColor('#345A60');
          Toggle({ type: ToggleType.Switch, isOn: this.draftOn }).selectedColor('#2F7D77')
            .onChange((v: boolean) => { this.draftOn = v; });
          Blank();
          Text('档位/开度').fontSize(12).fontColor('#345A60');
          Button('−').width(28).height(28).padding(0).backgroundColor('#E8F1EE').fontColor('#23645F')
            .onClick(() => { this.draftLevel = Math.max(0, this.draftLevel - 10); });
          Text(this.draftLevel.toString()).fontSize(13);
          Button('+').width(28).height(28).padding(0).backgroundColor('#E8F1EE').fontColor('#23645F')
            .onClick(() => { this.draftLevel = Math.min(100, this.draftLevel + 10); });
        }.width('100%');
        Button('保存规则').width('100%').height(44).backgroundColor('#2F7D77').onClick(() => { this.saveDraft(); });
        if (!this.isNew) {
          Button('删除规则').width('100%').height(38).backgroundColor('#F7EDEA').fontColor('#B45F36')
            .onClick(() => { this.removeDraft(); });
        }
      }.width('100%').padding(20);
    }.width('100%').height('100%');
  }

  build() {
    Stack() {
      Column({ space: 12 }) {
        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Text('智舍联动').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#1E3A3F');
            Text('智能宿舍自动化规则编排').fontSize(11).fontColor('#70858A');
          }.alignItems(HorizontalAlign.Start).layoutWeight(1);
          Text(`${this.rules.filter((rule: AutomationRule) => rule.enabled).length}/${this.rules.length} 启用`)
            .fontSize(11).fontColor('#2F7D77').padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor('#E4F2EE').borderRadius(9);
        }.width('100%');
        Row({ space: 8 }) {
          Button('控制台').fontSize(13).height(34).layoutWeight(1)
            .backgroundColor(this.tab === 0 ? '#2F7D77' : '#E6ECEC')
            .fontColor(this.tab === 0 ? '#FFFFFF' : '#4A6A6E')
            .onClick(() => { this.tab = 0; });
          Button('规则与日志').fontSize(13).height(34).layoutWeight(1)
            .backgroundColor(this.tab === 1 ? '#2F7D77' : '#E6ECEC')
            .fontColor(this.tab === 1 ? '#FFFFFF' : '#4A6A6E')
            .onClick(() => { this.tab = 1; });
        }.width('100%');
        Scroll() {
          if (this.tab === 0) {
            Column({ space: 14 }) {
              this.envCard();
              this.sceneCard();
              this.devicesSection();
              this.resultCard();
            }.width('100%');
          } else {
            this.rulesPage();
          }
        }.width('100%').layoutWeight(1).align(Alignment.TopStart);
      }
      .width('100%').height('100%').padding(16).backgroundColor('#F2F6F5');
      if (this.showEditor) {
        Column() { this.editorSheet() }
        .width('100%').height('100%').backgroundColor('#F7FAF9');
      }
    }.width('100%').height('100%');
  }
}
