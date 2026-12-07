export interface CityWeather {
  id: string;
  name: string;
  kind: number;
  condition: string;
  temp: number;
  low: number;
  high: number;
  aqi: number;
  wind: string;
  humidity: number;
}

export const CITIES: CityWeather[] = [
  {
    id: 'suqian', name: '宿迁', kind: 0, condition: '晴', temp: 24,
    low: 17, high: 27, aqi: 35, wind: '东南风 2级', humidity: 48
  },
  {
    id: 'nanjing', name: '南京', kind: 1, condition: '多云', temp: 22,
    low: 18, high: 25, aqi: 58, wind: '东风 3级', humidity: 62
  },
  {
    id: 'suzhou', name: '苏州', kind: 2, condition: '小雨', temp: 20,
    low: 16, high: 22, aqi: 42, wind: '东北风 2级', humidity: 81
  }
];

export interface HourWeather {
  time: string;
  temp: number;
  kind: number;
}

export interface DayWeather {
  day: string;
  low: number;
  high: number;
  kind: number;
}

export function makeHours(city: CityWeather): HourWeather[] {
  const offsets: number[] = [0, 1, 2, 2, 1, 0, -1, -2];
  return offsets.map((value: number, index: number): HourWeather => {
    return { time: `${index + 9}:00`, temp: city.temp + value, kind: city.kind };
  });
}

export function makeDays(city: CityWeather): DayWeather[] {
  const names: string[] = ['今天', '明天', '后天', '第4天', '第5天'];
  return names.map((name: string, index: number): DayWeather => {
    return {
      day: name, low: city.low + index % 2,
      high: city.high - index % 3, kind: index < 3 ? city.kind : 1
    };
  });
}
