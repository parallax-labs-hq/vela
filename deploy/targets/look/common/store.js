// Adds the window display to the store's home page and a footer to every page.
// The words come from the store's brand.js. Department links are ordinary
// searches: each product's description carries its department's name.
(function () {
  const S = window.STORE
  if (!S) return
  const el = (tag, cls, text) => {
    const e = document.createElement(tag)
    if (cls) e.className = cls
    if (text) e.textContent = text
    return e
  }
  const hero = el('section', 'store-hero')
  hero.setAttribute('aria-label', 'Store highlights')
  const words = el('div'), depts = el('nav', 'store-depts'), art = el('div', 'store-art')
  depts.setAttribute('aria-label', 'Departments')
  for (const d of S.departments) {
    const a = el('a', '', d)
    a.href = '#/search?q=' + encodeURIComponent(d)
    depts.append(a)
  }
  words.append(el('h1', '', S.headline), el('p', '', S.line), depts)
  hero.append(words, art)

  const foot = el('footer', 'store-foot')
  for (const [title, text] of S.footer) {
    const p = el('p')
    p.append(el('strong', '', title), text)
    foot.append(p)
  }

  const home = () => /^#?\/?(search)?\/?$/.test(location.hash)
  let waiting = false
  const place = () => {
    waiting = false
    const page = document.querySelector('app-search-result main')
    if (page && home()) {
      if (hero.parentNode !== page) page.prepend(hero)
    } else if (hero.isConnected) hero.remove()
    // Where the logo already says the name, a team's store still shows its team next to it.
    const name = S.logoSaysName && document.querySelector('app-navbar .app-name')
    const team = name && /, (Team \d+)\s*$/.exec(name.textContent)
    if (team && name.dataset.team !== team[1]) name.dataset.team = team[1]
    const box = document.querySelector('mat-sidenav-content')
    if (box && box.lastElementChild !== foot) box.append(foot)
  }
  const soon = () => { if (!waiting) { waiting = true; requestAnimationFrame(place) } }
  new MutationObserver(soon).observe(document.body, { childList: true, subtree: true })
  window.addEventListener('hashchange', soon)
  soon()
})()
