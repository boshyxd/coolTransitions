import { TransitionType, TransitionDirection, TransitionWaveOrigin } from "./types";
export { TransitionType, TransitionDirection, TransitionWaveOrigin };
export interface TransitionManagerOptions {
    readonly displayOrder?: number;
    readonly color?: Color3;
}
export declare class TransitionManager {
    private readonly gui;
    private readonly color;
    private readonly effects;
    private activeEffect?;
    private playing;
    private destroyed;
    private elapsed;
    private duration;
    private direction;
    private pendingResolve?;
    private connection?;
    constructor(playerGui: PlayerGui, options?: TransitionManagerOptions);
    isPlaying(): boolean;
    play(direction: TransitionDirection, duration: number, origin?: TransitionWaveOrigin, effectType?: TransitionType): Promise<void>;
    playInOut(duration: number, onMidpoint: () => void | Promise<void>, origin?: TransitionWaveOrigin, effectType?: TransitionType, holdTime?: number): Promise<void>;
    destroy(): void;
    private onRender;
    private getScreenSize;
    private getOrCreateEffect;
}
