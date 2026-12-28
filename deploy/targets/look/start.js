// Puts the store's look on, then starts Juice Shop as always.
//
// vela-instances mounts this folder read-only into the store's container and
// starts this file with VELA_STORE=gg, worstbuy or leftcoast. It adds three lines to the
// container's own copy of the page (two style sheets and one script, all from
// this folder, never the internet). If anything here fails, the store still
// starts, with Juice Shop's plain look.
const fs = require('node:fs')
const store = process.env.VELA_STORE
const page = '/juice-shop/frontend/dist/frontend/index.html'
try {
  if (!/^[a-z]+$/.test(store || '') || !fs.existsSync(`${__dirname}/${store}/brand.css`)) throw new Error(`no look called ${store}`)
  const html = fs.readFileSync(page, 'utf8')
  if (!html.includes('data-store=')) {
    const at = 'assets/public/look'
    const tags = `<link rel="stylesheet" href="${at}/common/store.css"><link rel="stylesheet" href="${at}/${store}/brand.css">` +
      `<script src="${at}/${store}/brand.js" defer></script><script src="${at}/common/store.js" defer></script>\n</head>`
    const out = html.replace('<html ', `<html data-store="${store}" `).replace('</head>', () => tags)
    if (!out.includes('data-store=') || !out.includes('store.js')) throw new Error('the page is not laid out as expected')
    fs.writeFileSync(page, out)
  }
} catch (e) {
  console.log(`vela look: plain look instead (${e.message})`)
}
require('/juice-shop/build/app.js')
