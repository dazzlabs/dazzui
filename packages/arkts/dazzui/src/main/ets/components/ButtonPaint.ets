import { RenderNode, FrameNode, NodeController, DrawContext, UIContext, LengthMetricsUnit } from '@kit.ArkUI'
import { drawing } from '@kit.ArkGraphics2D'
import { DazzTokens } from '../foundation/Tokens'

interface ButtonPaintData {
  width: number
  height: number
  density: number
  corners: number[]
  thickness: number
  offset: number
  color: string
  surface: string
  edge: string
  edgeWidth: number
  hasFocus: boolean
}

function padding(offset: number, thickness: number, density: number): number {
  // Whole physical pixels preserve the anchor's phase when the canvas grows.
  return Math.ceil((Math.max(0, offset) + thickness + 2) * density) / density
}

function sameData(a: ButtonPaintData | undefined, b: ButtonPaintData): boolean {
  if (!a) return false
  if (
    a.width !== b.width ||
    a.height !== b.height ||
    a.density !== b.density ||
    a.thickness !== b.thickness ||
    a.offset !== b.offset ||
    a.color !== b.color ||
    a.surface !== b.surface ||
    a.edge !== b.edge ||
    a.edgeWidth !== b.edgeWidth ||
    a.hasFocus !== b.hasFocus ||
    a.corners.length !== b.corners.length
  ) {
    return false
  }
  for (let i = 0; i < b.corners.length; i++) {
    if (a.corners[i] !== b.corners[i]) return false
  }
  return true
}

/** CSS solid outlines fill two nested, CSS-pixel-snapped rounded rectangles.
 * Draws directly onto DrawContext.canvas without allocating offscreen bitmaps.
 */
class ButtonPaintRender extends RenderNode {
  data?: ButtonPaintData
  constructor() { super(); this.lengthMetricsUnit = LengthMetricsUnit.PX; this.clipToFrame = false }
  draw(context: DrawContext): void {
    const data = this.data
    if (!data || data.width <= 0 || data.height <= 0) return
    if (!data.hasFocus && data.surface.startsWith('#00') && data.edge.startsWith('#00')) return
    const canvas = context.canvas
    const d = data.density
    const origin = padding(data.offset, data.thickness, d) * d
    // Match the reference's LayoutUnit grid before its integer CSS-pixel snap.
    const layout = (value: number): number => Math.trunc(value * 64) / 64
    const width = layout(data.width), height = layout(data.height)
    const baseWidth = Math.max(0, Math.round(width))
    const baseHeight = Math.max(0, Math.round(height))
    let scale: number = 1
    const c0 = data.corners[0] ?? 0, c1 = data.corners[1] ?? 0, c2 = data.corners[2] ?? 0, c3 = data.corners[3] ?? 0
    const s0 = c0 + c1, s1 = c1 + c2, s2 = c2 + c3, s3 = c3 + c0
    if (s0 > 0) scale = Math.min(scale, baseWidth / s0)
    if (s1 > 0) scale = Math.min(scale, baseHeight / s1)
    if (s2 > 0) scale = Math.min(scale, baseWidth / s2)
    if (s3 > 0) scale = Math.min(scale, baseHeight / s3)
    const uniformCorners = c0 === c1 && c1 === c2 && c2 === c3
    const hasCorners = c0 > 0 || c1 > 0 || c2 > 0 || c3 > 0
    const rect = (outset: number): drawing.RoundRect => {
      const left = origin + Math.round(-outset) * d
      const top = origin + Math.round(-outset) * d
      const right = origin + Math.round(width + outset) * d
      const bottom = origin + Math.round(height + outset) * d
      if (uniformCorners) {
        const radius = c0 > 0 ? Math.max(0, c0 * scale + outset) * d : 0
        return new drawing.RoundRect({ left, top, right, bottom }, radius, radius)
      }
      const box = new drawing.RoundRect({ left, top, right, bottom }, 0, 0)
      const r0 = c0 > 0 ? Math.max(0, c0 * scale + outset) * d : 0
      const r1 = c1 > 0 ? Math.max(0, c1 * scale + outset) * d : 0
      const r2 = c2 > 0 ? Math.max(0, c2 * scale + outset) * d : 0
      const r3 = c3 > 0 ? Math.max(0, c3 * scale + outset) * d : 0
      box.setCorner(drawing.CornerPos.TOP_LEFT_POS, r0, r0)
      box.setCorner(drawing.CornerPos.TOP_RIGHT_POS, r1, r1)
      box.setCorner(drawing.CornerPos.BOTTOM_RIGHT_POS, r2, r2)
      box.setCorner(drawing.CornerPos.BOTTOM_LEFT_POS, r3, r3)
      return box
    }
    const brushFor = (ink: string): drawing.Brush => {
      const brush = new drawing.Brush()
      brush.setAntiAlias(true)
      brush.setColor({ alpha: parseInt(ink.slice(1, 3), 16), red: parseInt(ink.slice(3, 5), 16),
        green: parseInt(ink.slice(5, 7), 16), blue: parseInt(ink.slice(7, 9), 16) })
      return brush
    }
    const base = rect(0)
    if (!data.surface.startsWith('#00')) {
      canvas.save()
      // Rounded CSS background fill retains its rounded border-box clip.
      // Square boxes do not need that additional antialiased clip.
      if (hasCorners) canvas.clipRoundRect(base, drawing.ClipOp.INTERSECT, true)
      canvas.attachBrush(brushFor(data.surface)); canvas.drawRoundRect(base); canvas.detachBrush()
      canvas.restore()
    }
    if (data.edgeWidth > 0 && !data.edge.startsWith('#00')) {
      canvas.attachBrush(brushFor(data.edge)); canvas.drawNestedRoundRect(base, rect(-data.edgeWidth)); canvas.detachBrush()
    }
    if (data.hasFocus && data.thickness > 0) {
      canvas.attachBrush(brushFor(data.color))
      canvas.drawNestedRoundRect(rect(data.offset + data.thickness), rect(data.offset))
      canvas.detachBrush()
    }
  }
}

class ButtonPaintController extends NodeController {
  private root?: FrameNode
  private render: ButtonPaintRender = new ButtonPaintRender()
  update(data: ButtonPaintData): void {
    if (sameData(this.render.data, data)) return
    this.render.data = data
    const pad = padding(data.offset, data.thickness, data.density)
    const width = data.width + 2 * pad, height = data.height + 2 * pad
    this.render.frame = { x: 0, y: 0, width: width * data.density, height: height * data.density }
    this.root?.commonAttribute.width(width).height(height)
    this.render.invalidate()
  }
  makeNode(ui: UIContext): FrameNode {
    if (!this.root) {
      this.root = new FrameNode(ui)
      const data = this.render.data
      if (data) {
        const pad = padding(data.offset, data.thickness, data.density)
        this.root.commonAttribute.width(data.width + 2 * pad).height(data.height + 2 * pad)
      }
      this.root.commonAttribute.hitTestBehavior(HitTestMode.None).touchable(false).focusable(false).accessibilityLevel('no-hide-descendants')
      const node = this.root.getRenderNode()
      if (node) { node.clipToFrame = false; node.appendChild(this.render) }
    }
    return this.root
  }
  dispose(): void { this.render.dispose(); this.root?.dispose(); this.root = undefined }
}

/** Passive control paint; layout, input and accessibility stay on the native Button. */
@Component
export struct DazzButtonPaint {
  @Consume('dazzui.theme') @Watch('sync') tokens: DazzTokens
  @Prop @Watch('sync') paintWidth: number = 0
  @Prop @Watch('sync') paintHeight: number = 0
  @Prop @Watch('sync') corners: number[] = [0, 0, 0, 0]
  @Prop anchorID: string = ''
  @Prop @Watch('sync') surfaceColor: string = '#00000000'
  @Prop @Watch('sync') edgeColor: string = '#00000000'
  @Prop @Watch('sync') edgeWidth: number = 0
  @Prop @Watch('sync') hasFocus: boolean = false
  @State private pad: number = 0
  private controller: ButtonPaintController = new ButtonPaintController()
  private dead: boolean = false
  sync(): void {
    if (this.dead) return
    const density = this.getUIContext().vp2px(1)
    const thickness = this.tokens.metric('focus.width')
    const offset = this.tokens.metric('focus.offset')
    const nextPad = padding(offset, thickness, density)
    if (this.pad !== nextPad) this.pad = nextPad
    this.controller.update({
      width: this.paintWidth,
      height: this.paintHeight,
      density,
      corners: [this.corners[0] ?? 0, this.corners[1] ?? 0, this.corners[2] ?? 0, this.corners[3] ?? 0],
      thickness,
      offset,
      color: this.tokens.focus(),
      surface: this.surfaceColor,
      edge: this.edgeColor,
      edgeWidth: this.edgeWidth,
      hasFocus: this.hasFocus,
    })
  }
  aboutToAppear(): void { this.sync() }
  aboutToDisappear(): void { this.dead = true; this.controller.dispose() }
  build() {
    Stack() {
      NodeContainer(this.controller).width(this.paintWidth + 2 * this.pad).height(this.paintHeight + 2 * this.pad)
        .position({ x: -this.pad, y: -this.pad }).clip(false)
        .hitTestBehavior(HitTestMode.None).touchable(false).focusable(false).accessibilityLevel('no-hide-descendants')
    }.width(this.paintWidth).height(this.paintHeight).clip(false).hitTestBehavior(HitTestMode.None).touchable(false).focusable(false).accessibilityLevel('no-hide-descendants')
  }
}
