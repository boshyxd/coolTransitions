import { TransitionDirection, TransitionWaveOrigin } from "./types";
import type { TransitionEffect } from "./types";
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
export declare class GridEffect implements TransitionEffect {
    private readonly config;
    private cells;
    private background;
    private color;
    private screenWidth;
    private screenHeight;
    constructor(config: GridConfig);
    build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3): void;
    prepare(origin: TransitionWaveOrigin): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
    private createImageCell;
    private createFrameCell;
    private getOriginPoint;
    private distanceTo;
}
export declare const HEXAGON_CONFIG: GridConfig;
export declare const TRIANGLE_CONFIG: GridConfig;
export declare const TILES_CONFIG: GridConfig;
export declare const POLKA_DOTS_CONFIG: GridConfig;
export declare const BLINDS_CONFIG: GridConfig;
export declare const CHECKERBOARD_CONFIG: GridConfig;
export declare const RANDOM_TILES_CONFIG: GridConfig;
export {};
