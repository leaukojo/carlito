"""Batch QA for static guide figures in a locally served reader (Playwright, Chromium, Pillow).

Run before and after the art change with the same selectors, then check the gallery:
  python3 tools/review_static.py URL gearbox-kinds REV knob='figure:has(svg[aria-label^="A schematic truck"])'
  python3 tools/review_static.py URL illustration-gallery --images 'knob-'
Use unique capture names. Inspect the captures for meaning and legibility separately.
"""
import argparse
import io
from pathlib import Path
import shutil
import time

from PIL import Image
from playwright.sync_api import sync_playwright


def checks(page, selectors, prefix):
    # Wait for inlining, open all enclosing disclosures, and decode photos once.
    for selector in selectors.values():
        page.locator(selector).wait_for(state='attached')
    count = page.evaluate("""async ({selectors,prefix}) => {
      const images = [];
      for (const selector of selectors) {
        const nodes = document.querySelectorAll(selector);
        if (nodes.length !== 1) throw Error(selector + ' matched ' + nodes.length);
        const node = nodes[0];
        for (let p = node; p; p = p.parentElement) if (p.matches('details')) p.open = true;
        images.push(...node.querySelectorAll('img'));
      }
      if (prefix) {
        for (const img of document.images)
          if (img.getAttribute('src')?.startsWith('img/review/' + prefix)) images.push(img);
        if (!images.length) throw Error('No gallery captures for ' + prefix);
      }
      await Promise.all(images.map(async img => {
        img.loading = 'eager';
        await img.decode();
        if (prefix && (img.closest('a')?.href !== img.src ||
            img.naturalWidth !== Number(img.getAttribute('width')) ||
            img.naturalHeight !== Number(img.getAttribute('height')))) throw Error(img.src);
      }));
      await document.fonts.ready;
      return images.length;
    }""", dict(selectors=list(selectors.values()), prefix=prefix))
    print(count, "images decoded")


def run(page, args, selectors):
    start = time.monotonic()
    page.goto(args.url.rstrip('#') + '#' + args.chapter)
    page.add_style_tag(content='.topbar { visibility: hidden }')
    if args.images:
        page.wait_for_selector('.review-pair')
    checks(page, selectors, args.images)
    loaded = time.monotonic()
    capture_time = 0
    for width in (1440, 390, 320):
        page.set_viewport_size(dict(width=width, height=900 if width == 1440 else 844))
        for theme in ('light', 'dark'):
            page.emulate_media(color_scheme=theme)
            page.wait_for_function("t => document.documentElement.dataset.theme === t", arg=theme)
            for zoom in (100, 125):
                boxes = page.evaluate("""async ({zoom, selectors}) => {
                  document.documentElement.style.fontSize = zoom + '%';
                  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
                  if (!selectors.length && document.documentElement.scrollWidth > innerWidth)
                    throw Error('Gallery overflow at ' + innerWidth + '/' + zoom);
                  return selectors.map(selector => {
                    const el = document.querySelector(selector);
                    const {x,y,width,height} = el.getBoundingClientRect();
                    if (!width || !height || x < -1 || x + width > innerWidth + 1 ||
                        el.scrollWidth > el.clientWidth + 1)
                      throw Error(selector + ' at ' + innerWidth + '/' + zoom);
                    return {x:x+scrollX,y:y+scrollY,width,height};
                  });
                }""", dict(zoom=zoom, selectors=list(selectors.values())))
                if zoom == 100 and (width, theme) in ((1440, 'light'), (320, 'dark')):
                    then = time.monotonic()
                    for name, box in zip(selectors, boxes):
                        data = page.screenshot(clip=box, full_page=True)
                        image = Image.open(io.BytesIO(data))
                        file = args.output / f'{name}-{args.revision}-{width}.webp'
                        image.save(file, quality=94)
                        print(file.name, image.size)
                    capture_time += time.monotonic() - then
    print(f'Load and decode {loaded-start:.1f}s, captures {capture_time:.1f}s, '
          f'12 layouts {time.monotonic()-loaded-capture_time:.1f}s')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('url')
    parser.add_argument('chapter')
    parser.add_argument('revision', nargs='?')
    parser.add_argument('figures', nargs='*', metavar='NAME=CSS')
    parser.add_argument('--images', help='gallery image filename prefix')
    parser.add_argument('--output', type=Path, default=Path('docs/guide/img/review'))
    args = parser.parse_args()
    if bool(args.images) == bool(args.figures):
        parser.error('Supply either NAME=CSS figures or --images')
    figures = dict(pair.split('=', 1) for pair in args.figures)
    if any(not name or Path(name).name != name for name in [*figures, args.revision or "gallery"]):
        parser.error("Use simple filenames for capture names and revision")
    args.output.mkdir(parents=True, exist_ok=True)
    if len(figures) != len(args.figures):
        parser.error('Capture names must be unique')
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=shutil.which('chromium'))
        print('Chromium', browser.version)
        run(browser.new_page(reduced_motion='reduce'), args, figures)
        browser.close()
