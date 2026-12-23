#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Looks at the built pages in Chrome: nothing wider than the window, no text cut off, enough contrast; and photographs
them. See README.md."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import threading

HERE = Path(__file__).resolve().parent
WIDTHS = (375, 768, 1200)
LOOK = r"""
const wait = ms => new Promise(done => setTimeout(done, ms));
const numbers = colour => { const c = document.createElement('canvas').getContext('2d', {willReadFrequently: true}); c.fillStyle = colour; c.fillRect(0, 0, 1, 1); return [...c.getImageData(0, 0, 1, 1).data]; };
const known = new Map(), rgb = colour => { if (!known.has(colour)) known.set(colour, numbers(colour)); return known.get(colour); };
const light = ([r, g, b]) => { const [x, y, z] = [r, g, b].map(v => { v /= 255; return v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }); return .2126 * x + .7152 * y + .0722 * z; };
const contrast = (a, b) => { const [x, y] = [light(a), light(b)].sort((p, q) => q - p); return (x + .05) / (y + .05); };
const name = e => e.tagName.toLowerCase() + (e.id ? '#' + e.id : '') + (e.className && typeof e.className === 'string' ? '.' + e.className.split(' ').join('.') : '') + ' ' + JSON.stringify((e.textContent || '').trim().slice(0, 50));
const look = (frame, width) => {
  const d = frame.contentDocument, w = frame.contentWindow, found = new Set();
  if (d.documentElement.scrollWidth > width) found.add(`the page is ${d.documentElement.scrollWidth} wide`);
  const scrolls = new Map(), inScroll = e => { if (!e || e === d.body) return false; if (!scrolls.has(e)) scrolls.set(e, ['auto', 'scroll'].includes(w.getComputedStyle(e).overflowX) || inScroll(e.parentElement)); return scrolls.get(e); };
  const back = e => { for (; e; e = e.parentElement) { const c = rgb(w.getComputedStyle(e).backgroundColor); if (c[3] === 255) return c; } return rgb('white'); };
  for (const e of d.body.querySelectorAll('*')) {
    if (e.closest('svg') && e.tagName !== 'svg' || e.closest('.glyphs')) continue;
    const box = e.getBoundingClientRect(), style = w.getComputedStyle(e);
    if (!box.width || style.visibility === 'hidden') continue;
    if (!inScroll(e.parentElement) && !inScroll(e) && (box.right > width + 1 || box.left < -1)) found.add(`beyond the edge (${Math.round(box.left)}–${Math.round(box.right)}): ${name(e)}`);
    if (style.overflowX === 'hidden' && !style.clipPath.includes('inset') && e.scrollWidth > e.clientWidth + 1) found.add(`cut off: ${name(e)}`);
    if ([...e.childNodes].some(n => n.nodeType === 3 && n.data.trim())) {
      const ratio = contrast(rgb(style.color), back(e)), size = parseFloat(style.fontSize), large = size >= 24 || size >= 18.6 && style.fontWeight >= 600;
      if (ratio < (large ? 3 : 4.5)) found.add(`contrast ${ratio.toFixed(2)}: ${name(e)}`);
      const range = d.createRange(); range.selectNodeContents(e);
      if (!inScroll(e)) for (const r of range.getClientRects()) if (r.right > width + 1 && r.width) { found.add(`text beyond the edge (${Math.round(r.right)}): ${name(e)}`); break; }
    }
  }
  for (const e of d.querySelectorAll('pre, .wide, .song')) if (e.scrollWidth > e.clientWidth + 1 && e.tabIndex < 0) found.add(`scrolls, but not by keyboard: ${name(e)}`);
  return [...found].slice(0, 8);
};
(async () => {
  const {pages, widths} = await (await fetch('/-/work')).json(), result = [];
  const frame = document.createElement('iframe'); frame.style = 'border:0;height:900px'; document.body.append(frame);
  for (const theme of ['light', 'dark']) { localStorage.setItem('theme', theme);
    for (const page of pages) { frame.style.width = '1200px'; await new Promise(done => { frame.onload = done; frame.src = '/' + page; });
      for (const width of widths) { frame.style.width = width + 'px'; await wait(30);
        for (const what of look(frame, width)) result.push(`${page}, ${width}, ${theme}: ${what}`); } } }
  // What the script of the pages does, by pointer and by keyboard.
  const open = async page => { await new Promise(done => { frame.onload = done; frame.src = '/' + page; }); await wait(50); return frame.contentDocument; };
  const expect = (what, right) => { if (!right) result.push(`does not work: ${what}`); };
  let d = await open('');
  d.querySelectorAll('.code [data-link=n1]')[0].focus();
  expect('home: a line of the file marks its note', d.querySelectorAll('svg .on').length === 1);
  d.querySelector('svg [data-link=key]').dispatchEvent(new PointerEvent('pointerover', {bubbles: true}));
  expect('home: a sign of the score marks its field', [...d.querySelectorAll('.code .on')].map(e => e.textContent).join() === '"key": [{"key": ["F#"]}]');
  const before = getComputedStyle(d.body).backgroundColor; d.getElementById('theme').click();
  expect('light and dark', before !== getComputedStyle(d.body).backgroundColor);
  d = await open('compare/#lyrics');
  const shown = () => [...d.querySelectorAll('.ex')].filter(e => !e.hidden).map(e => e.id).join();
  expect('comparison: the address opens its example', shown() === 'lyrics');
  d.querySelector('.pick [aria-selected=true]').dispatchEvent(new KeyboardEvent('keydown', {key: 'ArrowRight', bubbles: true}));
  expect('comparison: arrow keys', shown() === 'minuet');
  d.querySelector('#minuet [data-format=mnx]').click();
  expect('comparison: MNX', d.querySelector('#minuet [data-pane=xml]').hidden && !d.querySelector('#minuet [data-pane=mnx]').hidden);
  d.querySelector('#minuet [data-pane=mnx] [data-link=n8]').click();
  expect('comparison: a note of one file marks the others', d.querySelectorAll('#minuet .pane .on').length > 2 && d.querySelectorAll('#minuet svg .on').length === 1);
  d = await open('fields/');
  const find = d.getElementById('find'); find.value = 'bracket_shape'; find.dispatchEvent(new Event('input'));
  expect('fields: the filter', [...d.querySelectorAll('.index dd a')].filter(a => a.getBoundingClientRect().width).every(a => a.textContent.includes('bracket_shape')));
  frame.setAttribute('sandbox', 'allow-same-origin');
  d = await open('compare/');
  expect('without a script: the comparison shows every file', d.querySelectorAll('.pane').length === 21 && [...d.querySelectorAll('.pane')].every(e => e.getBoundingClientRect().height > 60));
  await fetch('/-/result', {method: 'POST', body: JSON.stringify(result)});
})().catch(error => fetch('/-/result', {method: 'POST', body: JSON.stringify([String(error.stack || error)])}));
"""


def chrome():
    for name in ("chrome-headless-shell", "google-chrome", "chromium", "chromium-browser", "chrome"):
        if found := shutil.which(name):
            return found
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--chrome", default=chrome(), help="the program; default: the first that is found")
    parser.add_argument("--dist", type=Path, default=HERE / "dist")
    parser.add_argument("--shots", type=Path, help="write pictures of the pages there instead of the checks")
    parser.add_argument("--pages", nargs="*", help="for --shots: only these, such as guide/time/")
    parser.add_argument("--widths", nargs="*", type=int, default=[1200, 375])
    parser.add_argument("--dark", action="store_true")
    parser.add_argument("--height", type=int, default=0, help="of the pictures; default: the whole page, at most 6000")
    args = parser.parse_args()
    if not args.chrome:
        sys.exit("no Chrome found; name it with --chrome")
    pages = [path.relative_to(args.dist).as_posix().removesuffix("index.html") for path in sorted(args.dist.rglob("*.html"))]
    done, answer = threading.Event(), []

    class Server(SimpleHTTPRequestHandler):
        def do_GET(self):
            special = {"/-/work": ("application/json", json.dumps({"pages": pages, "widths": WIDTHS})), "/-/": ("text/html", f"<!doctype html><meta charset=utf-8><body><script>{LOOK}</script>")}
            if self.path not in special:
                return super().do_GET()
            kind, text = special[self.path]
            self.send_response(200)
            self.send_header("Content-Type", kind)
            self.end_headers()
            self.wfile.write(text.encode())

        def do_POST(self):
            answer.extend(json.loads(self.rfile.read(int(self.headers["Content-Length"]))))
            self.send_response(204)
            self.end_headers()
            done.set()

        def log_message(self, *_):
            pass

    server = ThreadingHTTPServer(("127.0.0.1", 0), partial(Server, directory=args.dist))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    address = f"http://127.0.0.1:{server.server_port}/"
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as profile:
        base = [args.chrome, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={profile}"]
        if args.shots:
            args.shots.mkdir(parents=True, exist_ok=True)
            for page in args.pages if args.pages is not None else pages:
                for width in args.widths:
                    name = f"{page.strip('/').replace('/', '-').replace('.html', '') or 'home'}-{width}{'-dark' if args.dark else ''}.png"
                    themed = args.dist / f"-shot-{name}.html"  # a name of its own, for the memory of the browser
                    file = args.dist / (page + "index.html" if page.endswith("/") or not page else page)
                    text = file.read_text(encoding="utf-8").replace("<html ", f'<html data-theme="{"dark" if args.dark else "light"}" ', 1).replace("<head>", f'<head><base href="{address}{page}">', 1)
                    height = args.height
                    if not height:
                        themed.write_text(text.replace("</body>", '<script>addEventListener("load",()=>setTimeout(()=>{document.documentElement.dataset.height=document.documentElement.scrollHeight},300))</script></body>'), encoding="utf-8")
                        out = subprocess.run([*base, "--virtual-time-budget=5000", f"--window-size={width},900", "--dump-dom", f"{address}{themed.name}"], capture_output=True, text=True).stdout
                        height = min(6000, int(out.partition('data-height="')[2].partition('"')[0]))
                    themed.write_text(text, encoding="utf-8")
                    subprocess.run([*base, "--virtual-time-budget=5000", f"--window-size={width},{height}", f"--screenshot={args.shots / name}", f"{address}{themed.name}"], capture_output=True)
                    themed.unlink()
            return
        program = subprocess.Popen([*base, "--window-size=1300,1000", "--remote-debugging-port=0", address + "-/"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        finished = done.wait(600)
        program.terminate()
        program.wait()
    print(f"{len(pages)} pages at {', '.join(map(str, WIDTHS))} px, light and dark, and the scripts: {len(answer)} findings")
    sys.exit("\n".join(answer) or (0 if finished else "Chrome gave no answer"))


if __name__ == "__main__":
    main()
