import { createCircleContent, createDiamondContent } from "./images";
import { TransitionDirection, TransitionWaveOrigin } from "./types";

import type { TransitionEffect } from "./types";

const TRANSITION_COLOR = Color3.fromRGB(20, 20, 20);
const IMAGE_SIZE = 128;

// ---- Fade ----

export class FadeEffect implements TransitionEffect {
  private frame!: Frame;

  public build(gui: ScreenGui): void {
    this.frame = new Instance("Frame");
    this.frame.Name = "Fade";
    this.frame.Size = UDim2.fromScale(1, 1);
    this.frame.BackgroundColor3 = TRANSITION_COLOR;
    this.frame.BackgroundTransparency = 1;
    this.frame.BorderSizePixel = 0;
    this.frame.Visible = false;
    this.frame.Parent = gui;
  }

  public prepare(): void {}

  public update(progress: number, direction: TransitionDirection): void {
    const alpha = direction === TransitionDirection.In ? progress : 1 - progress;
    this.frame.BackgroundTransparency = 1 - alpha;
    this.frame.Visible = alpha > 0.01;
  }

  public show(): void {
    this.frame.BackgroundTransparency = 0;
    this.frame.Visible = true;
  }

  public hide(): void {
    this.frame.BackgroundTransparency = 1;
    this.frame.Visible = false;
  }

  public destroy(): void {
    this.frame.Destroy();
  }
}

// ---- Shape (Iris, Diamond, Box) ----

type ShapeMode = "iris" | "diamond" | "box";

export class ShapeEffect implements TransitionEffect {
  private element!: GuiObject;
  private maxSize = 0;
  private originX = 0;
  private originY = 0;
  private screenWidth = 0;
  private screenHeight = 0;

  public constructor(private readonly mode: ShapeMode) {}

  public build(gui: ScreenGui, screenWidth: number, screenHeight: number): void {
    this.screenWidth = screenWidth;
    this.screenHeight = screenHeight;
    const diagonal = math.sqrt(screenWidth * screenWidth + screenHeight * screenHeight);

    if (this.mode === "box") {
      this.maxSize = math.max(screenWidth, screenHeight);
      const frame = new Instance("Frame");
      frame.BackgroundColor3 = TRANSITION_COLOR;
      frame.BorderSizePixel = 0;
      frame.AnchorPoint = new Vector2(0.5, 0.5);
      frame.Visible = false;
      frame.Parent = gui;
      this.element = frame;
    } else if (this.mode === "diamond") {
      this.maxSize = diagonal;
      const frame = new Instance("Frame");
      frame.BackgroundColor3 = TRANSITION_COLOR;
      frame.BorderSizePixel = 0;
      frame.AnchorPoint = new Vector2(0.5, 0.5);
      frame.Rotation = 45;
      frame.Visible = false;
      frame.Parent = gui;
      this.element = frame;
    } else {
      this.maxSize = diagonal;
      const image = new Instance("ImageLabel");
      image.ImageContent = createCircleContent(IMAGE_SIZE);
      image.ImageColor3 = TRANSITION_COLOR;
      image.BackgroundTransparency = 1;
      image.ScaleType = Enum.ScaleType.Stretch;
      image.AnchorPoint = new Vector2(0.5, 0.5);
      image.Visible = false;
      image.Parent = gui;
      this.element = image;
    }
  }

  public prepare(origin: TransitionWaveOrigin): void {
    if (origin === TransitionWaveOrigin.Center) {
      this.originX = this.screenWidth / 2;
      this.originY = this.screenHeight / 2;
    } else if (origin === TransitionWaveOrigin.TopLeft) {
      this.originX = 0;
      this.originY = 0;
    } else {
      this.originX = this.screenWidth;
      this.originY = this.screenHeight;
    }
    this.element.Position = UDim2.fromOffset(this.originX, this.originY);
  }

  public update(progress: number, direction: TransitionDirection): void {
    const t = direction === TransitionDirection.In ? progress : 1 - progress;
    const size = math.floor(this.maxSize * t);

    if (this.mode === "box") {
      this.element.Size = UDim2.fromOffset(
        math.floor(this.screenWidth * t),
        math.floor(this.screenHeight * t),
      );
    } else {
      this.element.Size = UDim2.fromOffset(size, size);
    }
    this.element.Visible = t > 0.01;
  }

  public show(): void {
    this.element.Size = this.mode === "box"
      ? UDim2.fromOffset(this.screenWidth, this.screenHeight)
      : UDim2.fromOffset(this.maxSize, this.maxSize);
    this.element.Visible = true;
  }

  public hide(): void {
    this.element.Visible = false;
  }

  public destroy(): void {
    this.element.Destroy();
  }
}

// ---- Linear Wipe ----

export class LinearWipeEffect implements TransitionEffect {
  private frame!: Frame;
  private screenWidth = 0;
  private wipeFromLeft = true;

  public build(gui: ScreenGui, screenWidth: number): void {
    this.screenWidth = screenWidth;
    this.frame = new Instance("Frame");
    this.frame.Name = "LinearWipe";
    this.frame.Size = UDim2.fromScale(1, 1);
    this.frame.BackgroundColor3 = TRANSITION_COLOR;
    this.frame.BorderSizePixel = 0;
    this.frame.AnchorPoint = new Vector2(0, 0);
    this.frame.Visible = false;
    this.frame.Parent = gui;
  }

  public prepare(origin: TransitionWaveOrigin): void {
    this.wipeFromLeft = origin !== TransitionWaveOrigin.BottomRight;
  }

  public update(progress: number, direction: TransitionDirection): void {
    const t = direction === TransitionDirection.In ? progress : 1 - progress;
    const offset = this.wipeFromLeft
      ? math.floor(-this.screenWidth * (1 - t))
      : math.floor(this.screenWidth * (1 - t));
    this.frame.Position = UDim2.fromOffset(offset, 0);
    this.frame.Visible = t > 0.01;
  }

  public show(): void {
    this.frame.Position = UDim2.fromOffset(0, 0);
    this.frame.Visible = true;
  }

  public hide(): void {
    this.frame.Visible = false;
  }

  public destroy(): void {
    this.frame.Destroy();
  }
}

// ---- Split ----

export class SplitEffect implements TransitionEffect {
  private left!: Frame;
  private right!: Frame;
  private screenWidth = 0;
  private screenHeight = 0;

  public build(gui: ScreenGui, screenWidth: number, screenHeight: number): void {
    this.screenWidth = screenWidth;
    this.screenHeight = screenHeight;

    this.left = new Instance("Frame");
    this.left.BackgroundColor3 = TRANSITION_COLOR;
    this.left.BorderSizePixel = 0;
    this.left.AnchorPoint = new Vector2(1, 0);
    this.left.Size = UDim2.fromOffset(0, screenHeight);
    this.left.Visible = false;
    this.left.Parent = gui;

    this.right = new Instance("Frame");
    this.right.BackgroundColor3 = TRANSITION_COLOR;
    this.right.BorderSizePixel = 0;
    this.right.AnchorPoint = new Vector2(0, 0);
    this.right.Size = UDim2.fromOffset(0, screenHeight);
    this.right.Visible = false;
    this.right.Parent = gui;
  }

  public prepare(): void {
    const mid = math.floor(this.screenWidth / 2);
    this.left.Position = UDim2.fromOffset(mid, 0);
    this.right.Position = UDim2.fromOffset(mid, 0);
  }

  public update(progress: number, direction: TransitionDirection): void {
    const t = direction === TransitionDirection.In ? progress : 1 - progress;
    const halfWidth = math.ceil(this.screenWidth / 2) + 2;
    const w = math.floor(halfWidth * t);

    this.left.Size = UDim2.fromOffset(w, this.screenHeight);
    this.right.Size = UDim2.fromOffset(w, this.screenHeight);

    const visible = t > 0.01;
    this.left.Visible = visible;
    this.right.Visible = visible;
  }

  public show(): void {
    const halfWidth = math.ceil(this.screenWidth / 2) + 2;
    this.left.Size = UDim2.fromOffset(halfWidth, this.screenHeight);
    this.right.Size = UDim2.fromOffset(halfWidth, this.screenHeight);
    this.left.Visible = true;
    this.right.Visible = true;
  }

  public hide(): void {
    this.left.Visible = false;
    this.right.Visible = false;
  }

  public destroy(): void {
    this.left.Destroy();
    this.right.Destroy();
  }
}

// ---- Cross Wipe ----

export class CrossWipeEffect implements TransitionEffect {
  private horizontal!: Frame;
  private vertical!: Frame;
  private screenWidth = 0;
  private screenHeight = 0;

  public build(gui: ScreenGui, screenWidth: number, screenHeight: number): void {
    this.screenWidth = screenWidth;
    this.screenHeight = screenHeight;

    this.horizontal = new Instance("Frame");
    this.horizontal.BackgroundColor3 = TRANSITION_COLOR;
    this.horizontal.BorderSizePixel = 0;
    this.horizontal.AnchorPoint = new Vector2(0.5, 0.5);
    this.horizontal.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2);
    this.horizontal.Visible = false;
    this.horizontal.Parent = gui;

    this.vertical = new Instance("Frame");
    this.vertical.BackgroundColor3 = TRANSITION_COLOR;
    this.vertical.BorderSizePixel = 0;
    this.vertical.AnchorPoint = new Vector2(0.5, 0.5);
    this.vertical.Position = UDim2.fromOffset(screenWidth / 2, screenHeight / 2);
    this.vertical.Visible = false;
    this.vertical.Parent = gui;
  }

  public prepare(): void {}

  public update(progress: number, direction: TransitionDirection): void {
    const t = direction === TransitionDirection.In ? progress : 1 - progress;
    const w = math.floor(this.screenWidth * t);
    const h = math.floor(this.screenHeight * t);

    this.horizontal.Size = UDim2.fromOffset(this.screenWidth + 4, h);
    this.vertical.Size = UDim2.fromOffset(w, this.screenHeight + 4);

    const visible = t > 0.01;
    this.horizontal.Visible = visible;
    this.vertical.Visible = visible;
  }

  public show(): void {
    this.horizontal.Size = UDim2.fromOffset(this.screenWidth + 4, this.screenHeight);
    this.vertical.Size = UDim2.fromOffset(this.screenWidth, this.screenHeight + 4);
    this.horizontal.Visible = true;
    this.vertical.Visible = true;
  }

  public hide(): void {
    this.horizontal.Visible = false;
    this.vertical.Visible = false;
  }

  public destroy(): void {
    this.horizontal.Destroy();
    this.vertical.Destroy();
  }
}
