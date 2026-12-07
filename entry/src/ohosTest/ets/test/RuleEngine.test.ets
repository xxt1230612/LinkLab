import { describe, it, expect } from '@ohos/hypium';
import { AutomationRule, DeviceState, EnvState } from '../../../main/ets/common/Models';
import { runRules, validateEnv, validateRule } from '../../../main/ets/common/RuleEngine';
import { defaultDevices, defaultRules } from '../../../main/ets/common/LinkStore';

function env(temperature: number, humidity: number, light: number): EnvState {
  return { temperature: temperature, humidity: humidity, light: light };
}

export default function ruleEngineTest() {
  describe('RuleEngine', () => {
    it('hot_01_conflict_priority', 0, () => {
      const result = runRules(defaultRules(), env(33, 60, 800), defaultDevices());
      const fan = result.devices.find((d: DeviceState) => d.id === 'fan');
      const curtain = result.devices.find((d: DeviceState) => d.id === 'curtain');
      expect(fan?.on).assertTrue();
      expect(fan?.level).assertEqual(3);
      expect(curtain?.level).assertEqual(80);
      expect(result.conflicts.length).assertEqual(1);
      expect(result.events[0].ruleId).assertEqual('r4');
    });
    it('humid_02_night', 0, () => {
      const result = runRules(defaultRules(), env(25, 85, 50), defaultDevices());
      expect(result.devices.find((d: DeviceState) => d.id === 'humidifier')?.level).assertEqual(2);
      expect(result.devices.find((d: DeviceState) => d.id === 'light')?.on).assertFalse();
    });
    it('two_03_condition_true', 0, () => {
      const result = runRules(defaultRules(), env(25, 70, 50), defaultDevices());
      expect(result.devices.find((d: DeviceState) => d.id === 'light')?.level).assertEqual(60);
      expect(result.triggered.includes('r3')).assertTrue();
    });
    it('two_04_condition_false', 0, () => {
      const result = runRules(defaultRules(), env(25, 85, 50), defaultDevices());
      expect(result.triggered.includes('r3')).assertFalse();
      expect(result.devices.find((d: DeviceState) => d.id === 'light')?.on).assertFalse();
    });
    it('priority_05_extreme', 0, () => {
      const result = runRules(defaultRules(), env(34, 50, 100), defaultDevices());
      expect(result.devices.find((d: DeviceState) => d.id === 'fan')?.level).assertEqual(3);
      expect(result.triggered.includes('r1')).assertTrue();
    });
    it('disabled_06_rule', 0, () => {
      const rules: AutomationRule[] = defaultRules();
      rules[3].enabled = false;
      const result = runRules(rules, env(34, 50, 100), defaultDevices());
      expect(result.devices.find((d: DeviceState) => d.id === 'fan')?.level).assertEqual(2);
    });
    it('boundary_07_temp28', 0, () => {
      const result = runRules(defaultRules(), env(28, 50, 100), defaultDevices());
      expect(result.triggered.includes('r1')).assertFalse();
      expect(result.devices.find((d: DeviceState) => d.id === 'fan')?.on).assertFalse();
    });
    it('boundary_08_humidity70', 0, () => {
      const result = runRules(defaultRules(), env(25, 70, 100), defaultDevices());
      expect(result.triggered.includes('r2')).assertFalse();
    });
    it('invalid_09_env', 0, () => {
      expect(() => runRules(defaultRules(), env(51, 50, 100), defaultDevices()))
        .assertThrowError('温度须为-10至50的整数');
    });
    it('invalid_10_rule_level', 0, () => {
      const rules: AutomationRule[] = defaultRules();
      rules[0].actions[0].level = 101;
      expect(() => validateRule(rules[0])).assertThrowError('设备档位须为0至100的整数');
    });
    it('invalid_11_empty_name', 0, () => {
      const rules: AutomationRule[] = defaultRules();
      rules[0].name = '';
      expect(() => validateRule(rules[0])).assertThrowError('规则名称不能为空');
    });
    it('empty_12_no_rules', 0, () => {
      const result = runRules([], env(30, 60, 300), defaultDevices());
      expect(result.events.length).assertEqual(0);
      expect(result.devices.find((d: DeviceState) => d.id === 'fan')?.on).assertFalse();
    });
  });
}
