@Component
export struct WeatherIcon {
  @Prop kind: number = 0;
  @Prop iconSize: number = 64;

  build() {
    Stack() {
      Circle().width('54%').height('54%').fill('#FFD979')
        .position({ x: '29%', y: '11%' });
      Circle().width('70%').height('70%').fill('#19FFD979')
        .position({ x: '21%', y: '3%' });
      if (this.kind > 0) {
        Ellipse().width('74%').height('34%').fill('#F5FAFF')
          .position({ x: '9%', y: '45%' });
        Circle().width('40%').height('40%').fill('#F5FAFF')
          .position({ x: '24%', y: '28%' });
      }
      if (this.kind === 2) {
        Rect().width('5%').height('14%').radius(2).fill('#9BD9FF')
          .rotate({ angle: 20 }).position({ x: '30%', y: '82%' });
        Rect().width('5%').height('14%').radius(2).fill('#9BD9FF')
          .rotate({ angle: 20 }).position({ x: '53%', y: '82%' });
      }
    }.width(this.iconSize).height(this.iconSize);
  }
}
