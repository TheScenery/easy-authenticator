import { generate } from "../otp/otp"
import { OtpConfig, OtpResult } from "../otp/type";
import { formatCode } from "../utils/formatter"

const AVATAR_GRADIENTS: string[][] = [
  ['#24292F', '#57606A'],
  ['#4285F4', '#34A853'],
  ['#FF7A18', '#FF4D2D'],
  ['#7C3AED', '#EC4899'],
  ['#0EA5E9', '#2563EB'],
  ['#10B981', '#059669'],
];

@Preview
@ComponentV2
export struct PasswordItem {
  @Param @Require config: OtpConfig;
  @Param @Require time: number;

  @Computed
  get otpResult(): OtpResult {
    return generate(this.config, this.time);
  }

  @Computed
  get remaining(): number {
    return Math.max(0, this.otpResult.total - this.otpResult.current);
  }

  @Computed
  get isWarning(): boolean {
    return this.remaining <= 8;
  }

  @Computed
  get progressPercent(): string {
    const total = this.otpResult.total > 0 ? this.otpResult.total : 1;
    const percent = Math.max(0, Math.min(100, Math.round(this.remaining * 100 / total)));
    return `${percent}%`;
  }

  @Computed
  get avatarLetter(): string {
    const issuer = this.config.issuer.trim();
    const source = issuer.length > 0 ? issuer : this.config.label.trim();
    return source.length > 0 ? source.charAt(0).toUpperCase() : '?';
  }

  @Computed
  get avatarColors(): string[] {
    const key = `${this.config.issuer}${this.config.label}`;
    let hash = 0;
    for (let i = 0; i < key.length; i++) {
      hash = (hash * 31 + key.charCodeAt(i)) | 0;
    }
    return AVATAR_GRADIENTS[Math.abs(hash) % AVATAR_GRADIENTS.length];
  }

  @Computed
  get avatarStart(): string {
    return this.avatarColors[0];
  }

  @Computed
  get avatarEnd(): string {
    return this.avatarColors[1];
  }

  build() {
    Column() {
      Row() {
        Row() {
          Stack() {
            Text(this.avatarLetter)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.on_brand'))
          }
          .width(42)
          .height(42)
          .borderRadius(14)
          .linearGradient({
            angle: 135,
            colors: [[this.avatarStart, 0], [this.avatarEnd, 1]]
          })

          Column() {
            Text(this.config.issuer)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.config.label)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 3 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 12 })
        }
        .layoutWeight(1)
        .alignItems(VerticalAlign.Center)

        Stack() {
          Progress({
            value: this.remaining,
            total: this.otpResult.total,
            type: ProgressType.Ring
          })
            .width(44)
            .height(44)
            .color(this.isWarning ? $r('app.color.warn_orange') : $r('app.color.brand_blue'))
            .backgroundColor(this.isWarning ? $r('app.color.ring_track_warn') : $r('app.color.ring_track'))
            .style({ strokeWidth: 4 })

          Text(`${this.remaining}`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isWarning ? $r('app.color.warn_orange') : $r('app.color.text_primary'))
        }
        .width(44)
        .height(44)
        .margin({ left: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(formatCode(this.otpResult.code))
        .width('100%')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.isWarning ? $r('app.color.warn_orange') : $r('app.color.text_emphasize'))
        .letterSpacing(1.5)
        .margin({ top: 16, bottom: 12 })

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .borderRadius(3)
          .backgroundColor($r('app.color.track_bg'))
        Row()
          .width(this.progressPercent)
          .height(6)
          .borderRadius(3)
          .backgroundColor(this.isWarning ? $r('app.color.warn_orange') : $r('app.color.brand_blue'))
      }
      .width('100%')
      .height(6)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 18, bottom: 16 })
    .borderRadius(24)
    .backgroundColor($r('app.color.card_bg'))
    .border({ width: 1, color: $r('app.color.card_border') })
    .shadow({
      radius: 20,
      color: $r('app.color.card_shadow'),
      offsetX: 0,
      offsetY: 8
    })
  }
}
