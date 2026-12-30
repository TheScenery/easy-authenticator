import { scanBarcode, scanCore } from "@kit.ScanKit";
import { hilog } from "@kit.PerformanceAnalysisKit";
import { OtpConfig } from "../otp/type";
import { parseUrl } from "../otp/util";

@ComponentV2
export struct Header {
  @Event addNew?: (config: OtpConfig) => void

  processScanResult(value: string) {
    if (this.addNew) {
      const parsedConfig = parseUrl(value);
      if (parsedConfig) {
        this.addNew(parsedConfig);
      }
    }
  }

  async scanCode() {
    let options: scanBarcode.ScanOptions = {
      scanTypes: [scanCore.ScanType.QR_CODE],
      enableMultiMode: true,
      enableAlbum: true
    };
    try {
      const result = await scanBarcode.startScanForResult(getContext(this), options);
      hilog.info(0x0001, '[Scan QRcode]',
        `Succeeded in getting ScanResult by promise with options, result is ${JSON.stringify(result)}`);
      this.processScanResult(result.originalValue);
    } catch (error) {
      hilog.error(0x0001, '[Scan CPSample]',
        `Failed to start the scanning service. Code:${error.code}, message: ${error.message}`);
    }
  }

  build() {
    Row() {
      Column() {
        Text($r("app.string.EntryAbility_label"))
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .letterSpacing(-0.5)
        Text($r("app.string.app_subtitle"))
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_secondary'))
          .letterSpacing(1.4)
          .margin({ top: 5 })
      }
      .alignItems(HorizontalAlign.Start)

      Button() {
        SymbolGlyph($r('sys.symbol.plus'))
          .fontSize(22)
          .fontColor([Color.White])
      }
      .width(46)
      .height(46)
      .padding(0)
      .borderRadius(23)
      .backgroundColor(Color.Transparent)
      .linearGradient({
        angle: 135,
        colors: [['#3B82F6', 0], ['#6366F1', 1]]
      })
      .shadow({
        radius: 18,
        color: '#4D3B82F6',
        offsetX: 0,
        offsetY: 6
      })
      .onClick(this.scanCode.bind(this))
    }
    .width("100%")
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .padding({
      left: 22,
      right: 22,
      top: 8,
      bottom: 20
    })
  }
}
