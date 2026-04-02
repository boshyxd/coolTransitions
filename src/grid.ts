import { createHexagonContent, createCircleContent, createTriangleContent } from "./images";
import { TransitionDirection, TransitionWaveOrigin } from "./types";

import type { TransitionEffect } from "./types";

const TRANSITION_COLOR = Color3.fromRGB(20, 20, 20);
const IMAGE_SIZE = 128;

function easeOutQuad(t: number): number {
  return 1 - (1 - t) * (1 - t);
}

function easeInQuad(t: number): number {
  return t * t;
}

interface CellSpec {
  readonly x: number;
  readonly y: number;
  readonly width: number;
  readonly height: number;
  readonly rotation?: number;
}

export interface GridConfig {
  readonly content?: Content;
  readonly scaleUniform: boolean;
  readonly spread: number;
  readonly randomThreshold: boolean;
  cells(screenWidth: number, screenHeight: number): CellSpec[];
}

interface GridCell {
  readonly element: GuiObject;
  readonly x: number;
  readonly y: number;
  readonly fullWidth: number;
  readonly fullHeight: number;
  threshold: number;
}

const BG_FADE_START = 0.95;
const BG_FADE_RANGE = 1 - BG_FADE_START;

export class GridEffect implements TransitionEffect {
  private cells: GridCell[] = [];
  private background!: Frame;
  private screenWidth = 0;
  private screenHeight = 0;

  public constructor(private readonly config: GridConfig) {}

  public build(gui: ScreenGui, screenWidth: number, screenHeight: number): void {
    this.screenWidth = screenWidth;
    this.screenHeight = screenHeight;

    this.background = new Instance("Frame");
    this.background.Name = "GridBackground";
    this.background.Size = UDim2.fromScale(1, 1);
    this.background.BackgroundColor3 = TRANSITION_COLOR;
    this.background.BackgroundTransparency = 1;
    this.background.BorderSizePixel = 0;
    this.background.ZIndex = 0;
    this.background.Visible = false;
    this.background.Parent = gui;

    const specs = this.config.cells(screenWidth, screenHeight);

    for (const spec of specs) {
      const element = this.config.content !== undefined
        ? this.createImageCell(spec)
        : this.createFrameCell(spec);

      element.ZIndex = 1;
      element.Parent = gui;
      this.cells.push({
        element, x: spec.x, y: spec.y,
        fullWidth: spec.width, fullHeight: spec.height, threshold: 0,
      });
    }
  }

  public prepare(origin: TransitionWaveOrigin): void {
    if (this.config.randomThreshold) {
      for (const cell of this.cells) cell.threshold = math.random();
      return;
    }

    const [originX, originY] = this.getOriginPoint(origin);
    let maxDist = 0;
    for (const cell of this.cells) {
      const dist = this.distanceTo(cell, originX, originY);
      if (dist > maxDist) maxDist = dist;
    }
    if (maxDist === 0) return;
    for (const cell of this.cells) {
      cell.threshold = this.distanceTo(cell, originX, originY) / maxDist;
    }
  }

  public update(progress: number, direction: TransitionDirection): void {
    const isIn = direction === TransitionDirection.In;
    const adjusted = isIn ? progress : 1 - progress;
    const spread = this.config.spread;

    const bgAlpha = math.clamp((adjusted - BG_FADE_START) / BG_FADE_RANGE, 0, 1);
    this.background.BackgroundTransparency = 1 - bgAlpha;
    this.background.Visible = bgAlpha > 0;

    for (const cell of this.cells) {
      const linearT = math.clamp(
        (adjusted - cell.threshold * spread) / (1 - spread), 0, 1,
      );
      const easedT = isIn ? easeOutQuad(linearT) : 1 - easeInQuad(1 - linearT);

      if (this.config.scaleUniform) {
        const size = math.floor(cell.fullWidth * easedT);
        cell.element.Size = UDim2.fromOffset(size, size);
      } else {
        cell.element.Size = UDim2.fromOffset(cell.fullWidth, math.floor(cell.fullHeight * easedT));
      }
      cell.element.Visible = easedT > 0.01;
    }
  }

  public show(): void {
    this.background.BackgroundTransparency = 0;
    this.background.Visible = true;
    for (const cell of this.cells) {
      cell.element.Size = UDim2.fromOffset(cell.fullWidth, cell.fullHeight);
      cell.element.Visible = true;
    }
  }

  public hide(): void {
    this.background.BackgroundTransparency = 1;
    this.background.Visible = false;
    for (const cell of this.cells) cell.element.Visible = false;
  }

  public destroy(): void {
    this.background.Destroy();
    for (const cell of this.cells) cell.element.Destroy();
    this.cells = [];
  }

  private createImageCell(spec: CellSpec): ImageLabel {
    const image = new Instance("ImageLabel");
    image.ImageContent = this.config.content!;
    image.ImageColor3 = TRANSITION_COLOR;
    image.BackgroundTransparency = 1;
    image.ScaleType = Enum.ScaleType.Stretch;
    image.AnchorPoint = new Vector2(0.5, 0.5);
    image.Position = UDim2.fromOffset(spec.x, spec.y);
    image.Size = UDim2.fromOffset(spec.width, spec.height);
    image.Visible = false;
    if (spec.rotation !== undefined) image.Rotation = spec.rotation;
    return image;
  }

  private createFrameCell(spec: CellSpec): Frame {
    const frame = new Instance("Frame");
    frame.BackgroundColor3 = TRANSITION_COLOR;
    frame.BorderSizePixel = 0;
    frame.AnchorPoint = new Vector2(0.5, 0.5);
    frame.Position = UDim2.fromOffset(spec.x, spec.y);
    frame.Size = UDim2.fromOffset(spec.width, spec.height);
    frame.Visible = false;
    return frame;
  }

  private getOriginPoint(origin: TransitionWaveOrigin): [number, number] {
    if (origin === TransitionWaveOrigin.Center) {
      return [this.screenWidth / 2, this.screenHeight / 2];
    }
    if (origin === TransitionWaveOrigin.TopLeft) return [0, 0];
    return [this.screenWidth, this.screenHeight];
  }

  private distanceTo(cell: GridCell, ox: number, oy: number): number {
    const dx = cell.x - ox;
    const dy = cell.y - oy;
    return math.sqrt(dx * dx + dy * dy);
  }
}

// ---- Grid Configs ----

function rectGrid(
  screenWidth: number, screenHeight: number, cellSize: number, overflow: number,
  offsetRows = false, checkerboard = false, displaySize?: number,
): CellSpec[] {
  const specs: CellSpec[] = [];
  const size = displaySize ?? cellSize;
  const totalW = screenWidth + overflow * 2;
  const totalH = screenHeight + overflow * 2;
  const cols = math.ceil(totalW / cellSize) + 1;
  const rows = math.ceil(totalH / cellSize) + 1;

  for (let col = 0; col < cols; col++) {
    for (let row = 0; row < rows; row++) {
      if (checkerboard && (col + row) % 2 !== 0) continue;
      const x = col * cellSize - overflow + (offsetRows && row % 2 === 1 ? cellSize / 2 : 0);
      const y = row * cellSize - overflow;
      specs.push({ x, y, width: size, height: size });
    }
  }
  return specs;
}

const HEX_RADIUS = 55;
const HEX_DISPLAY = 2 * HEX_RADIUS;

export const HEXAGON_CONFIG: GridConfig = {
  content: createHexagonContent(IMAGE_SIZE),
  scaleUniform: true,
  spread: 0.65,
  randomThreshold: false,
  cells(sw, sh) {
    const specs: CellSpec[] = [];
    const colSpacing = 1.5 * HEX_RADIUS;
    const rowSpacing = math.sqrt(3) * HEX_RADIUS;
    const oddOffset = rowSpacing / 2;
    const ov = HEX_DISPLAY;
    const cols = math.ceil((sw + ov * 2) / colSpacing) + 1;
    const rows = math.ceil((sh + ov * 2) / rowSpacing) + 1;
    for (let c = 0; c < cols; c++) {
      for (let r = 0; r < rows; r++) {
        specs.push({
          x: c * colSpacing - ov,
          y: r * rowSpacing + (c % 2 === 1 ? oddOffset : 0) - ov,
          width: HEX_DISPLAY, height: HEX_DISPLAY,
        });
      }
    }
    return specs;
  },
};

const TRI_RADIUS = 50;
const TRI_DISPLAY = math.ceil(2 * TRI_RADIUS * 1.45);

export const TRIANGLE_CONFIG: GridConfig = {
  content: createTriangleContent(IMAGE_SIZE),
  scaleUniform: true,
  spread: 0.65,
  randomThreshold: false,
  cells(sw, sh) {
    const specs: CellSpec[] = [];
    const colSpacing = TRI_RADIUS * math.sqrt(3) / 2;
    const rowSpacing = TRI_RADIUS * 1.5;
    const ov = TRI_DISPLAY;
    const cols = math.ceil((sw + ov * 2) / colSpacing) + 1;
    const rows = math.ceil((sh + ov * 2) / rowSpacing) + 1;
    for (let c = 0; c < cols; c++) {
      for (let r = 0; r < rows; r++) {
        const pointsDown = (c + r) % 2 === 1;
        specs.push({
          x: c * colSpacing - ov,
          y: r * rowSpacing - ov,
          width: TRI_DISPLAY, height: TRI_DISPLAY,
          rotation: pointsDown ? 180 : 0,
        });
      }
    }
    return specs;
  },
};

const TILE_SIZE = 80;

export const TILES_CONFIG: GridConfig = {
  scaleUniform: true,
  spread: 0.65,
  randomThreshold: false,
  cells(sw, sh) { return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE); },
};

const DOT_SPACING = 70;
const DOT_DISPLAY = math.ceil(DOT_SPACING * 1.5);

export const POLKA_DOTS_CONFIG: GridConfig = {
  content: createCircleContent(IMAGE_SIZE),
  scaleUniform: true,
  spread: 0.55,
  randomThreshold: false,
  cells(sw, sh) { return rectGrid(sw, sh, DOT_SPACING, DOT_SPACING, true, false, DOT_DISPLAY); },
};

const STRIPE_HEIGHT = 60;

export const BLINDS_CONFIG: GridConfig = {
  scaleUniform: false,
  spread: 0.4,
  randomThreshold: false,
  cells(sw, sh) {
    const specs: CellSpec[] = [];
    const fullWidth = sw + 200;
    const rows = math.ceil((sh + STRIPE_HEIGHT * 2) / STRIPE_HEIGHT) + 1;
    for (let r = 0; r < rows; r++) {
      specs.push({ x: sw / 2, y: r * STRIPE_HEIGHT - STRIPE_HEIGHT, width: fullWidth, height: STRIPE_HEIGHT });
    }
    return specs;
  },
};

const CHECKER_DISPLAY = math.ceil(TILE_SIZE * 1.45);

export const CHECKERBOARD_CONFIG: GridConfig = {
  scaleUniform: true,
  spread: 0.6,
  randomThreshold: false,
  cells(sw, sh) { return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE, false, true, CHECKER_DISPLAY); },
};

export const RANDOM_TILES_CONFIG: GridConfig = {
  scaleUniform: true,
  spread: 0.85,
  randomThreshold: true,
  cells(sw, sh) { return rectGrid(sw, sh, TILE_SIZE, TILE_SIZE); },
};
