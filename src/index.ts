import { RunService } from "@rbxts/services";

import {
  GridEffect,
  HEXAGON_CONFIG, TRIANGLE_CONFIG, TILES_CONFIG,
  POLKA_DOTS_CONFIG, BLINDS_CONFIG, CHECKERBOARD_CONFIG, RANDOM_TILES_CONFIG,
} from "./grid";
import { FadeEffect, ShapeEffect, LinearWipeEffect, SplitEffect, CrossWipeEffect } from "./overlays";
import { TransitionType, TransitionDirection, TransitionWaveOrigin } from "./types";

import type { TransitionEffect } from "./types";

export { TransitionType, TransitionDirection, TransitionWaveOrigin };

const DEFAULT_COLOR = Color3.fromRGB(20, 20, 20);
const DEFAULT_SCREEN_WIDTH = 1920;
const DEFAULT_SCREEN_HEIGHT = 1080;

function easeInOutSine(t: number): number {
  return -(math.cos(math.pi * t) - 1) / 2;
}

function createEffect(effectType: TransitionType): TransitionEffect {
  switch (effectType) {
    case TransitionType.Fade: return new FadeEffect();
    case TransitionType.Iris: return new ShapeEffect("iris");
    case TransitionType.Diamond: return new ShapeEffect("diamond");
    case TransitionType.Box: return new ShapeEffect("box");
    case TransitionType.LinearWipe: return new LinearWipeEffect();
    case TransitionType.Split: return new SplitEffect();
    case TransitionType.CrossWipe: return new CrossWipeEffect();
    case TransitionType.Hexagon: return new GridEffect(HEXAGON_CONFIG);
    case TransitionType.Triangle: return new GridEffect(TRIANGLE_CONFIG);
    case TransitionType.Tiles: return new GridEffect(TILES_CONFIG);
    case TransitionType.PolkaDots: return new GridEffect(POLKA_DOTS_CONFIG);
    case TransitionType.Blinds: return new GridEffect(BLINDS_CONFIG);
    case TransitionType.Checkerboard: return new GridEffect(CHECKERBOARD_CONFIG);
    case TransitionType.RandomTiles: return new GridEffect(RANDOM_TILES_CONFIG);
  }
}

export interface TransitionManagerOptions {
  readonly displayOrder?: number;
  readonly color?: Color3;
}

export class TransitionManager {
  private readonly gui: ScreenGui;
  private readonly color: Color3;
  private readonly effects = new Map<TransitionType, TransitionEffect>();
  private activeEffect?: TransitionEffect;
  private playing = false;
  private destroyed = false;
  private elapsed = 0;
  private duration = 0;
  private direction = TransitionDirection.In;
  private pendingResolve?: () => void;
  private connection?: RBXScriptConnection;

  public constructor(playerGui: PlayerGui, options?: TransitionManagerOptions) {
    this.color = options?.color ?? DEFAULT_COLOR;

    this.gui = new Instance("ScreenGui");
    this.gui.Name = "TransitionOverlay";
    this.gui.IgnoreGuiInset = true;
    this.gui.DisplayOrder = options?.displayOrder ?? 99;
    this.gui.Enabled = false;
    this.gui.ResetOnSpawn = false;
    this.gui.Parent = playerGui;

    this.connection = RunService.RenderStepped.Connect((dt) => this.onRender(dt));
  }

  public isPlaying(): boolean {
    return this.playing;
  }

  public play(
    direction: TransitionDirection,
    duration: number,
    origin = TransitionWaveOrigin.Center,
    effectType = TransitionType.Hexagon,
  ): Promise<void> {
    if (this.destroyed) {
      throw "TransitionManager has been destroyed";
    }

    if (this.playing) {
      this.playing = false;
      this.activeEffect?.hide();
      const resolve = this.pendingResolve;
      this.pendingResolve = undefined;
      resolve?.();
    }

    const effect = this.getOrCreateEffect(effectType);
    this.activeEffect = effect;
    this.gui.Enabled = true;

    effect.prepare(origin);
    this.elapsed = 0;
    this.duration = duration;
    this.direction = direction;
    this.playing = true;

    return new Promise((resolve) => {
      this.pendingResolve = resolve;
    });
  }

  public async playInOut(
    duration: number,
    onMidpoint: () => void | Promise<void>,
    origin = TransitionWaveOrigin.Center,
    effectType = TransitionType.Hexagon,
    holdTime = 0,
  ): Promise<void> {
    await this.play(TransitionDirection.In, duration / 2, origin, effectType);
    await Promise.resolve(onMidpoint());
    if (holdTime > 0) {
      await new Promise<void>((resolve) => {
        task.delay(holdTime, () => resolve());
      });
    }
    await this.play(TransitionDirection.Out, duration / 2, origin, effectType);
  }

  public destroy(): void {
    if (this.destroyed) return;
    this.destroyed = true;

    this.connection?.Disconnect();
    this.connection = undefined;
    for (const [, effect] of this.effects) effect.destroy();
    this.effects.clear();
    this.gui.Destroy();
  }

  private onRender(dt: number): void {
    if (!this.playing || !this.activeEffect) return;

    this.elapsed += dt;
    const rawProgress = math.clamp(this.elapsed / this.duration, 0, 1);
    const progress = easeInOutSine(rawProgress);

    this.activeEffect.update(progress, this.direction);

    if (rawProgress < 1) return;

    this.playing = false;

    if (this.direction === TransitionDirection.Out) {
      this.activeEffect.hide();
      this.gui.Enabled = false;
    }

    const resolve = this.pendingResolve;
    this.pendingResolve = undefined;
    resolve?.();
  }

  private getScreenSize(): [number, number] {
    const wasEnabled = this.gui.Enabled;
    if (!wasEnabled) {
      this.gui.Enabled = true;
      RunService.RenderStepped.Wait();
    }
    const sw = this.gui.AbsoluteSize.X;
    const sh = this.gui.AbsoluteSize.Y;
    if (!wasEnabled) {
      this.gui.Enabled = false;
    }
    if (sw <= 0 || sh <= 0) {
      return [DEFAULT_SCREEN_WIDTH, DEFAULT_SCREEN_HEIGHT];
    }
    return [sw, sh];
  }

  private getOrCreateEffect(effectType: TransitionType): TransitionEffect {
    let effect = this.effects.get(effectType);
    if (effect) return effect;

    effect = createEffect(effectType);
    const [sw, sh] = this.getScreenSize();
    effect.build(this.gui, sw, sh, this.color);
    this.effects.set(effectType, effect);
    return effect;
  }
}
