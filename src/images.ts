import { AssetService } from "@rbxts/services";

const SQRT3_OVER_2 = math.sqrt(3) / 2;

function createImage(size: number, test: (px: number, py: number, radius: number) => boolean): Content {
  const halfSize = size / 2;
  const radius = halfSize + 1;
  const editableImage = AssetService.CreateEditableImage({ Size: new Vector2(size, size) });
  const buf = buffer.create(size * size * 4);

  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      if (test(x - halfSize, y - halfSize, radius)) {
        const offset = (y * size + x) * 4;
        buffer.writeu8(buf, offset, 255);
        buffer.writeu8(buf, offset + 1, 255);
        buffer.writeu8(buf, offset + 2, 255);
        buffer.writeu8(buf, offset + 3, 255);
      }
    }
  }

  editableImage.WritePixelsBuffer(Vector2.zero, new Vector2(size, size), buf);
  return Content.fromObject(editableImage);
}

export function createHexagonContent(size: number): Content {
  return createImage(size, (px, py, r) => {
    const ax = math.abs(px);
    const ay = math.abs(py);
    return ay <= SQRT3_OVER_2 * r && SQRT3_OVER_2 * ax + 0.5 * ay <= SQRT3_OVER_2 * r;
  });
}

export function createCircleContent(size: number): Content {
  return createImage(size, (px, py, r) => px * px + py * py <= r * r);
}

export function createTriangleContent(size: number): Content {
  return createImage(size, (px, py, r) => {
    return py <= r / 2 && math.sqrt(3) * (py + r) >= 3 * math.abs(px);
  });
}

export function createDiamondContent(size: number): Content {
  return createImage(size, (px, py, r) => math.abs(px) + math.abs(py) <= r);
}
