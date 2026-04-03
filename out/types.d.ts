export declare const enum TransitionType {
    Fade = "Fade",
    Iris = "Iris",
    Diamond = "Diamond",
    Box = "Box",
    LinearWipe = "LinearWipe",
    Split = "Split",
    CrossWipe = "CrossWipe",
    Hexagon = "Hexagon",
    Triangle = "Triangle",
    Tiles = "Tiles",
    PolkaDots = "PolkaDots",
    Blinds = "Blinds",
    Checkerboard = "Checkerboard",
    RandomTiles = "RandomTiles"
}
export declare const enum TransitionDirection {
    In = "In",
    Out = "Out"
}
export declare const enum TransitionWaveOrigin {
    Center = "Center",
    TopLeft = "TopLeft",
    BottomRight = "BottomRight"
}
export interface TransitionEffect {
    build(gui: ScreenGui, screenWidth: number, screenHeight: number, color: Color3): void;
    prepare(origin: TransitionWaveOrigin): void;
    update(progress: number, direction: TransitionDirection): void;
    show(): void;
    hide(): void;
    destroy(): void;
}
