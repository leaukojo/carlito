"""Capture Fine Line and Weight transfer controls from a locally served guide."""
import shutil
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright


def capture(page, url, folder):
    page.goto(url + '#illustration-styles')
    disc = page.locator('[data-reference] [data-study="disc"]')
    disc.locator('.is-art svg').wait_for()
    page.evaluate('document.fonts.ready')
    disc.screenshot(path=folder / 'exploded.png')
    disc.locator('#is-disc').fill('0')
    disc.screenshot(path=folder / 'closed.png')

    page.goto(url + '#weight-transfer')
    widget = page.locator('[data-widget="weight-transfer"]')
    # Keep the sticky guide header out of captures taller than the viewport.
    page.add_style_tag(content='.topbar { visibility: hidden }')
    mode = widget.locator('.wt-modes, select')
    mode.wait_for()
    page.evaluate('document.fonts.ready')
    for state in ('brake', 'drive', 'corner'):
        if widget.locator('select').count():  # pre-migration baseline
            mode.select_option(state)
        else:
            mode.locator(f'button[value="{state}"]').click()
        widget.screenshot(path=folder / (state + '.png'))
    acceleration = widget.locator('input[type=range]').nth(1)
    for value in ('0', '12'):
        acceleration.fill(value)
        widget.screenshot(path=folder / ('corner-' + value + '.png'))


if __name__ == '__main__':
    _, url, destination = sys.argv
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=shutil.which('chromium'))
        print('Chromium', browser.version)
        for width, height in ((1440, 900), (390, 844), (320, 844)):
            for theme in ('light', 'dark'):
                page = browser.new_page(viewport=dict(width=width, height=height),
                                        color_scheme=theme, reduced_motion='reduce')
                capture(page, url, Path(destination) / f'{width}-{theme}')
                page.close()
        browser.close()
