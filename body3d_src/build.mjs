import esbuild from 'esbuild';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const entryFile = path.join(__dirname, 'src', 'main.js');
const outDir = path.join(rootDir, 'assets', 'body3d');
const outFile = path.join(outDir, 'body_viewer.html');

async function build() {
  const result = await esbuild.build({
    entryPoints: [entryFile],
    bundle: true,
    minify: true,
    format: 'iife',
    platform: 'browser',
    target: ['es2019'],
    write: false,
    legalComments: 'none',
    logLevel: 'info',
  });

  const jsCode = result.outputFiles[0].text.replace(/<\/script/gi, '<\\/script');

  const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover" />
  <title>MyoForge 3D Anatomy</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
    html, body {
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: #05070B;
      background-image: radial-gradient(circle at 50% 42%, #111827 0%, #090D16 48%, #05070B 100%);
      touch-action: none;
      user-select: none;
      -webkit-user-select: none;
      font-family: -apple-system, BlinkMacSystemFont, 'SF Pro Text', 'Segoe UI', Roboto, sans-serif;
    }
    #viewer-canvas {
      display: block;
      width: 100%;
      height: 100%;
      outline: none;
      cursor: grab;
    }
    #viewer-canvas:active {
      cursor: grabbing;
    }
    #webgl-error {
      display: none;
      position: fixed;
      inset: 0;
      align-items: center;
      justify-content: center;
      text-align: center;
      padding: 24px;
      color: #9CA9BC;
      font-size: 13px;
      line-height: 1.5;
      background: #05070B;
    }
  </style>
</head>
<body>
  <canvas id="viewer-canvas"></canvas>
  <div id="webgl-error">WebGL is unavailable on this device. Switch to 2D view.</div>
  <script>${jsCode}</script>
</body>
</html>
`;

  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(outFile, html, 'utf8');

  const sizeKb = (Buffer.byteLength(html, 'utf8') / 1024).toFixed(1);
  console.log(`Built self-contained 3D viewer: ${outFile} (${sizeKb} KB)`);
}

build().catch((err) => {
  console.error(err);
  process.exit(1);
});
