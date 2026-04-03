import { TransitionDirection, TransitionWaveOrigin } from "./types";
import type { TransitionEffect } from "./types";
export declare class FadeEffect implements TransitionEffect {
    private frame;
    build(gui: ScreenGui, _sw: number, _sh: number, color: Color3): void;
    prepare(): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
type ShapeMode = "iris" | "diamond" | "box";
export declare class ShapeEffect implements TransitionEffect {
    private readonly mode;
    private element;
    private maxSize;
    private originX;
    private originY;
    private screenWidth;
    private screenHeight;
    constructor(mode: ShapeMode);
    build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3): void;
    prepare(origin: TransitionWaveOrigin): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
export declare class LinearWipeEffect implements TransitionEffect {
    private frame;
    private screenWidth;
    private wipeFromLeft;
    build(gui: ScreenGui, screenWidth: number, _sh: number, color: Color3): void;
    prepare(origin: TransitionWaveOrigin): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
export declare class SplitEffect implements TransitionEffect {
    private left;
    private right;
    private screenWidth;
    private screenHeight;
    build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3): void;
    prepare(): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
export declare class CrossWipeEffect implements TransitionEffect {
    private horizontal;
    private vertical;
    private screenWidth;
    private screenHeight;
    build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3): void;
    prepare(): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
export {};
