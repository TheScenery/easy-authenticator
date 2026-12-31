import { Header } from '../components/Header';
import { PasswordItem } from '../components/PasswordItem';
import { OtpConfig } from '../otp/type';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { addConfig, deleteConfig as removeConfig, getConfigs } from '../datamodule/datamodule';

@Entry
@ComponentV2
struct Index {
  intervalId: number | null = null;
  @Local time: number = Date.now();
  @Local configs: OtpConfig[] = []

  tick(): void {
    const now = Math.floor(Date.now() / 1000) * 1000;
    if (now !== this.time) {
      this.time = now;
    }
  }

  async loadConfigs() {
    try {
      this.configs = await getConfigs();
    } catch (error) {
      hilog.error(0x0001, '[Easy authenticator]', `Failed to load configs: ${JSON.stringify(error)}`);
    }
  }

  aboutToAppear(): void {
    this.loadConfigs();
  }

  onPageShow(): void {
    this.tick();
    if (this.intervalId !== null) {
      clearInterval(this.intervalId);
      this.intervalId = null;
    }
    this.intervalId = setInterval(() => {
      this.tick();
    }, 1000)
  }

  onPageHide(): void {
    if (this.intervalId !== null) {
      clearInterval(this.intervalId);
      this.intervalId = null;
    }
  }

  deleteConfig(config: OtpConfig) {
    // Update the list optimistically so the delete click responds immediately;
    // persistence happens in the background.
    this.configs = this.configs.filter((item: OtpConfig) => item.secret !== config.secret);
    removeConfig(config).catch((error: Error) => {
      hilog.error(0x0001, '[Easy authenticator]', `Failed to delete config: ${JSON.stringify(error)}`);
      this.loadConfigs();
    });
  }

  async addNew(config: OtpConfig) {
    const next = this.configs.slice();
    next.push(config);
    this.configs = next;
    try {
      await addConfig(config);
    } catch (error) {
      hilog.error(0x0001, '[Easy authenticator]', `Failed to save config: ${JSON.stringify(error)}`);
      this.loadConfigs();
    }
  }

  @Builder
  itemEnd(config: OtpConfig) {
    Column() {
      SymbolGlyph($r('sys.symbol.trash'))
        .fontSize(20)
        .fontColor([Color.White])
      Text($r('app.string.delete'))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.on_brand'))
        .margin({ top: 4 })
    }
    .width(72)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .margin({ left: 10 })
    .borderRadius(22)
    .backgroundColor($r('app.color.delete_red'))
    .onClick(() => this.deleteConfig(config))
  }

  @Builder
  buildListView() {
    List({ space: 14 }) {
      ForEach(this.configs, (config: OtpConfig) => {
        ListItem() {
          PasswordItem({ config, time: this.time })
        }.swipeAction({
          end: {
            builder: () => {
              this.itemEnd(config);
            },
          }
        })
      }, (config: OtpConfig) => config.secret)
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 18, right: 18, top: 2, bottom: 8 })
    .scrollBar(BarState.Off)
  }

  @Builder
  buildEmptyView() {
    Column() {
      Stack() {
        SymbolGlyph($r('sys.symbol.lock'))
          .fontSize(46)
          .fontColor([$r('app.color.brand_blue')])
      }
      .width(104)
      .height(104)
      .borderRadius(32)
      .backgroundColor($r('app.color.empty_icon_bg'))
      .border({ width: 1, color: $r('app.color.empty_icon_border') })
      .margin({ bottom: 24 })

      Text($r('app.string.empty_title'))
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Text($r('app.string.empty_sub'))
        .fontSize(13.5)
        .lineHeight(22)
        .textAlign(TextAlign.Center)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 10 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding({ left: 36, right: 36, bottom: 60 })
  }

  build() {
    Column() {
      Header({ addNew: this.addNew.bind(this) })
      if (this.configs.length > 0) {
        this.buildListView()
        Text($r('app.string.swipe_hint'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .fontSize(11.5)
          .fontColor($r('app.color.text_muted'))
          .padding({ top: 4, bottom: 14 })
      } else {
        this.buildEmptyView()
      }
    }
    .height('100%')
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .linearGradient({
      angle: 180,
      colors: [[$r('app.color.page_bg_top'), 0], [$r('app.color.page_bg_bottom'), 1]]
    })
  }
}
