export type EnvKey = 'temperature' | 'humidity' | 'light';
export type DeviceId = 'light' | 'fan' | 'curtain' | 'humidifier';

export interface EnvState {
  temperature: number;
  humidity: number;
  light: number;
}

export interface Condition {
  key: EnvKey;
  op: string;
  value: number;
}

export interface RuleAction {
  deviceId: DeviceId;
  on: boolean;
  level: number;
}

export interface AutomationRule {
  id: string;
  name: string;
  enabled: boolean;
  priority: number;
  conditions: Condition[];
  actions: RuleAction[];
}

export interface DeviceState {
  id: DeviceId;
  name: string;
  icon: string;
  on: boolean;
  level: number;
}

export interface EngineEvent {
  order: number;
  ruleId: string;
  ruleName: string;
  text: string;
}

export interface EngineResult {
  devices: DeviceState[];
  events: EngineEvent[];
  conflicts: string[];
  triggered: string[];
}

export interface RunRecord {
  id: number;
  time: string;
  scene: string;
  summary: string;
  detail: string;
}

export interface Snapshot {
  rules: AutomationRule[];
  devices: DeviceState[];
  env: EnvState;
  logs: RunRecord[];
}
