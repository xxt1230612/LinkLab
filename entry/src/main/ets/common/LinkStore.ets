import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { AutomationRule, Condition, DeviceId, DeviceState, EnvState, RuleAction, RunRecord, Snapshot } from './Models';

const DB_NAME: string = 'link_lab.db';

async function openDb(context: common.Context): Promise<relationalStore.RdbStore> {
  const config: relationalStore.StoreConfig = { name: DB_NAME, securityLevel: relationalStore.SecurityLevel.S1 };
  const db = await relationalStore.getRdbStore(context.getApplicationContext(), config);
  await db.executeSql('CREATE TABLE IF NOT EXISTS RuleItem (id TEXT PRIMARY KEY, name TEXT, enabled INTEGER, priority INTEGER, conditions TEXT, actions TEXT)');
  await db.executeSql('CREATE TABLE IF NOT EXISTS DeviceItem (id TEXT PRIMARY KEY, name TEXT, icon TEXT, onValue INTEGER, level INTEGER)');
  await db.executeSql('CREATE TABLE IF NOT EXISTS EnvItem (key TEXT PRIMARY KEY, value INTEGER)');
  await db.executeSql('CREATE TABLE IF NOT EXISTS RunLog (id INTEGER PRIMARY KEY AUTOINCREMENT, time TEXT, scene TEXT, summary TEXT, detail TEXT)');
  return db;
}

export function defaultRules(): AutomationRule[] {
  return [
    { id: 'r1', name: '高温通风', enabled: true, priority: 20,
      conditions: [{ key: 'temperature', op: '>', value: 28 }],
      actions: [{ deviceId: 'fan', on: true, level: 2 }] },
    { id: 'r2', name: '潮湿加湿', enabled: true, priority: 30,
      conditions: [{ key: 'humidity', op: '>', value: 70 }],
      actions: [{ deviceId: 'humidifier', on: true, level: 2 }] },
    { id: 'r3', name: '暗光照明', enabled: true, priority: 40,
      conditions: [{ key: 'light', op: '<', value: 120 }, { key: 'humidity', op: '<', value: 80 }],
      actions: [{ deviceId: 'light', on: true, level: 60 }] },
    { id: 'r4', name: '极端高温强风', enabled: true, priority: 10,
      conditions: [{ key: 'temperature', op: '>', value: 32 }],
      actions: [{ deviceId: 'fan', on: true, level: 3 }] },
    { id: 'r5', name: '强光遮阳', enabled: true, priority: 50,
      conditions: [{ key: 'light', op: '>', value: 700 }],
      actions: [{ deviceId: 'curtain', on: true, level: 80 }] }
  ];
}

export function defaultDevices(): DeviceState[] {
  return [
    { id: 'light', name: '照明灯', icon: '💡', on: false, level: 0 },
    { id: 'fan', name: '风扇', icon: '🌀', on: false, level: 0 },
    { id: 'curtain', name: '窗帘', icon: '🪟', on: false, level: 0 },
    { id: 'humidifier', name: '加湿器', icon: '💧', on: false, level: 0 }
  ];
}

export function defaultEnv(): EnvState { return { temperature: 26, humidity: 55, light: 300 }; }

async function seed(db: relationalStore.RdbStore): Promise<void> {
  for (const rule of defaultRules()) {
    await db.executeSql('INSERT OR IGNORE INTO RuleItem VALUES (?,?,?,?,?,?)', [rule.id, rule.name,
      rule.enabled ? 1 : 0, rule.priority, JSON.stringify(rule.conditions), JSON.stringify(rule.actions)]);
  }
  for (const device of defaultDevices()) {
    await db.executeSql('INSERT OR IGNORE INTO DeviceItem VALUES (?,?,?,?,?)',
      [device.id, device.name, device.icon, device.on ? 1 : 0, device.level]);
  }
  const env = defaultEnv();
  await db.executeSql("INSERT OR IGNORE INTO EnvItem VALUES ('temperature',?)", [env.temperature]);
  await db.executeSql("INSERT OR IGNORE INTO EnvItem VALUES ('humidity',?)", [env.humidity]);
  await db.executeSql("INSERT OR IGNORE INTO EnvItem VALUES ('light',?)", [env.light]);
}

async function loadRules(db: relationalStore.RdbStore): Promise<AutomationRule[]> {
  const rules: AutomationRule[] = [];
  const rows = await db.querySql('SELECT id,name,enabled,priority,conditions,actions FROM RuleItem ORDER BY priority,id');
  try {
    while (rows.goToNextRow()) {
      rules.push({ id: rows.getString(0), name: rows.getString(1), enabled: rows.getLong(2) === 1,
        priority: rows.getLong(3), conditions: JSON.parse(rows.getString(4)) as Condition[],
        actions: JSON.parse(rows.getString(5)) as RuleAction[] });
    }
  } finally { rows.close(); }
  return rules;
}

async function loadDevices(db: relationalStore.RdbStore): Promise<DeviceState[]> {
  const devices: DeviceState[] = [];
  const rows = await db.querySql('SELECT id,name,icon,onValue,level FROM DeviceItem');
  try {
    while (rows.goToNextRow()) {
      devices.push({ id: rows.getString(0) as DeviceId, name: rows.getString(1), icon: rows.getString(2),
        on: rows.getLong(3) === 1, level: rows.getLong(4) });
    }
  } finally { rows.close(); }
  return devices;
}

async function loadEnv(db: relationalStore.RdbStore): Promise<EnvState> {
  const env: EnvState = defaultEnv();
  const rows = await db.querySql('SELECT key,value FROM EnvItem');
  try {
    while (rows.goToNextRow()) {
      const key = rows.getString(0);
      const value = rows.getLong(1);
      if (key === 'temperature') { env.temperature = value; }
      if (key === 'humidity') { env.humidity = value; }
      if (key === 'light') { env.light = value; }
    }
  } finally { rows.close(); }
  return env;
}

async function loadLogs(db: relationalStore.RdbStore): Promise<RunRecord[]> {
  const logs: RunRecord[] = [];
  const rows = await db.querySql('SELECT id,time,scene,summary,detail FROM RunLog ORDER BY id DESC LIMIT 8');
  try {
    while (rows.goToNextRow()) {
      logs.push({ id: rows.getLong(0), time: rows.getString(1), scene: rows.getString(2),
        summary: rows.getString(3), detail: rows.getString(4) });
    }
  } finally { rows.close(); }
  return logs;
}

export async function loadSnapshot(context: common.Context): Promise<Snapshot> {
  const db = await openDb(context);
  try {
    await seed(db);
    return { rules: await loadRules(db), devices: await loadDevices(db), env: await loadEnv(db), logs: await loadLogs(db) };
  } finally { await db.close(); }
}

export async function saveRule(context: common.Context, rule: AutomationRule): Promise<void> {
  const db = await openDb(context);
  try {
    await db.executeSql('INSERT OR REPLACE INTO RuleItem VALUES (?,?,?,?,?,?)', [rule.id, rule.name,
      rule.enabled ? 1 : 0, rule.priority, JSON.stringify(rule.conditions), JSON.stringify(rule.actions)]);
  } finally { await db.close(); }
}

export async function deleteRule(context: common.Context, id: string): Promise<void> {
  const db = await openDb(context);
  try { await db.executeSql('DELETE FROM RuleItem WHERE id = ?', [id]); }
  finally { await db.close(); }
}

export async function saveDevices(context: common.Context, devices: DeviceState[]): Promise<void> {
  const db = await openDb(context);
  try {
    for (const device of devices) {
      await db.executeSql('UPDATE DeviceItem SET onValue=?, level=? WHERE id=?',
        [device.on ? 1 : 0, device.level, device.id]);
    }
  } finally { await db.close(); }
}

export async function saveEnv(context: common.Context, env: EnvState): Promise<void> {
  const db = await openDb(context);
  try {
    await db.executeSql("INSERT OR REPLACE INTO EnvItem VALUES ('temperature',?)", [env.temperature]);
    await db.executeSql("INSERT OR REPLACE INTO EnvItem VALUES ('humidity',?)", [env.humidity]);
    await db.executeSql("INSERT OR REPLACE INTO EnvItem VALUES ('light',?)", [env.light]);
  } finally { await db.close(); }
}

export async function addLog(context: common.Context, scene: string, summary: string, detail: string): Promise<void> {
  const db = await openDb(context);
  try {
    const now = new Date();
    const time = `${now.getMonth() + 1}/${now.getDate()} ${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}`;
    await db.executeSql('INSERT INTO RunLog (time,scene,summary,detail) VALUES (?,?,?,?)', [time, scene, summary, detail]);
  } finally { await db.close(); }
}

export async function reloadLogs(context: common.Context): Promise<RunRecord[]> {
  const db = await openDb(context);
  try { return await loadLogs(db); }
  finally { await db.close(); }
}

export async function clearLogs(context: common.Context): Promise<void> {
  const db = await openDb(context);
  try { await db.executeSql('DELETE FROM RunLog'); }
  finally { await db.close(); }
}
