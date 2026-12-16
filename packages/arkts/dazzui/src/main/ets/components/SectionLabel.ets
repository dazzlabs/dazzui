import { DazzTokens } from '../foundation/Tokens'
import { DazzTint } from '../foundation/TokenTypes'

@Component
export struct DazzSectionLabel {
  @Consume('dazzui.theme') tokens: DazzTokens
  @Prop label: string = ''
  @Prop faint: boolean = false
  @Prop tint: DazzTint = 'neutral'
  build() {
    Text(this.label)
      .fontSize(this.tokens.fontSize(this.tokens.type('labelTiny').size))
      .fontWeight(this.tokens.type('labelTiny').weight)
      .lineHeight(this.tokens.fontSize(this.tokens.type('labelTiny').leading))
      .fontColor(
        this.faint
          ? this.tokens.color('content-faint')
          : this.tint === 'neutral'
            ? this.tokens.color('content-subtle')
            : this.tokens.paint('plain', 'content', 'normal', this.tint)
      )
  }
}
