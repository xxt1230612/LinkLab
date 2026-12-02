import { AutomationRule, Condition, DeviceId, DeviceState, EngineEvent, EngineResult, EnvState, RuleAction } from './Models';

function deviceName(id: string): string {
  if (id === 'light') { return '照明灯'; }
  if (id === 'fan') { return '风扇'; }
  if (id === 'curtain') { return '窗帘'; }
  return '加湿器';
}

export function validateEnv(env: EnvState): void {
  if (!Number.isInteger(env.temperature) || env.temperature < -10 || env.temperature > 50) {
    throw new Error('温度须为-10至50的整数');
  }
  if (!Number.isInteger(env.humidity) || env.humidity < 0 || env.humidity > 100) {
    throw new Error('湿度须为0至100的整数');
  }
  if (!Number.isInteger(env.light) || env.light < 0 || env.light > 2000) {
    throw new Error('光照须为0至2000的整数');
  }
}

export function validateRule(rule: AutomationRule): void {
  if (rule.name.trim().length === 0) { throw new Error('规则名称不能为空'); }
  if (!Number.isInteger(rule.priority) || rule.priority < 1 || rule.priority > 99) {
    throw new Error('优先级须为1至99的整数');
  }
  if (rule.conditions.length < 1 || rule.conditions.length > 2) {
    throw new Error('规则须包含1至2个条件');
  }
  if (rule.actions.length < 1 || rule.actions.length > 2) {
    throw new Error('规则须包含1至2个动作');
  }
  for (const condition of rule.conditions) {
    if (!['temperature', 'humidity', 'light'].includes(condition.key)) {
      throw new Error('环境类型无效');
    }
    if (!['>', '>=', '<', '<='].includes(condition.op)) {
      throw new Error('比较符无效');
    }
    if (!Number.isInteger(condition.value)) { throw new Error('条件阈值须为整数'); }
  }
  for (const action of rule.actions) {
    if (!['light', 'fan', 'curtain', 'humidifier'].includes(action.deviceId)) {
      throw new Error('设备类型无效');
    }
    if (!Number.isInteger(action.level) || action.level < 0 || action.level > 100) {
      throw new Error('设备档位须为0至100的整数');
    }
  }
}

export function envValue(env: EnvState, key: string): number {
  if (key === 'temperature') { return env.temperature; }
  if (key === 'humidity') { return env.humidity; }
  return env.light;
}

export function compare(value: number, op: string, target: number): boolean {
  if (op === '>') { return value > target; }
  if (op === '>=') { return value >= target; }
  if (op === '<') { return value < target; }
  if (op === '<=') { return value <= target; }
  throw new Error('比较符无效');
}

export function evaluate(rule: AutomationRule, env: EnvState): boolean {
  return rule.conditions.every((condition: Condition) => compare(envValue(env, condition.key), condition.op, condition.value));
}

export function conditionText(condition: Condition): string {
  const name: string = condition.key === 'temperature' ? '温度' : (condition.key === 'humidity' ? '湿度' : '光照');
  return `${name}${condition.op}${condition.value}`;
}

export function actionText(action: RuleAction): string {
  const device: string = deviceName(action.deviceId);
  return `${device}${action.on ? '开' : '关'}${action.on ? `(${action.level})` : ''}`;
}

function applyAction(devices: DeviceState[], action: RuleAction): void {
  const target = devices.find((device: DeviceState) => device.id === action.deviceId);
  if (target === undefined) { throw new Error('动作设备不存在'); }
  target.on = action.on;
  target.level = action.on ? action.level : 0;
}

export function runRules(rules: AutomationRule[], env: EnvState, devices: DeviceState[]): EngineResult {
  validateEnv(env);
  const resultDevices: DeviceState[] = devices.map((device: DeviceState): DeviceState => ({
    id: device.id, name: device.name, icon: device.icon, on: device.on, level: device.level
  }));
  const sorted: AutomationRule[] = rules.filter((rule: AutomationRule) => rule.enabled)
    .sort((a: AutomationRule, b: AutomationRule) => a.priority - b.priority || a.id.localeCompare(b.id));
  const claimed: Map<string, string> = new Map();
  const events: EngineEvent[] = [];
  const conflicts: string[] = [];
  const triggered: string[] = [];
  let order: number = 0;
  for (const rule of sorted) {
    if (!evaluate(rule, env)) { continue; }
    triggered.push(rule.id);
    for (const action of rule.actions) {
      const owner: string | undefined = claimed.get(action.deviceId);
      if (owner !== undefined) {
        conflicts.push(`${rule.name} 的 ${deviceName(action.deviceId)} 动作被更高优先级规则占用，已跳过`);
        continue;
      }
      applyAction(resultDevices, action);
      claimed.set(action.deviceId, rule.id);
      order++;
      events.push({
        order: order, ruleId: rule.id, ruleName: rule.name,
        text: `${rule.name} → ${actionText(action)}`
      });
    }
  }
  return { devices: resultDevices, events: events, conflicts: conflicts, triggered: triggered };
}
