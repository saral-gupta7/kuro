const $ = (q, from = document) => from.querySelector(q), all = (q, from = document) => [...from.querySelectorAll(q)]
const root = document.documentElement, moves = root.classList.contains('moves')
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), clock = t => `${Math.floor(t / 60)}:${String(Math.floor(t % 60)).padStart(2, '0')}`
const wait = ms => new Promise(r => setTimeout(r, ms))
const say = (box, text) => { const s = $('.said', box); s.textContent = text; s.classList.add('on'); clearTimeout(s.quiet); s.quiet = setTimeout(() => s.classList.remove('on'), 1300) }
const fit = c => { const k = Math.min(devicePixelRatio || 1, 2), w = Math.round(c.clientWidth * k), h = Math.round(c.clientHeight * k); if (c.width !== w || c.height !== h) { c.width = w; c.height = h } return k }
/** Follows a finger or the mouse over `el`, as a part of its width. */
const pull = (el, to) => {
  const set = e => { const r = el.getBoundingClientRect(); to(clamp((e.clientX - r.x) / r.width), e) }
  el.onpointerdown = e => { el.setPointerCapture(e.pointerId); el.held = true; set(e) }
  el.onpointermove = e => { if (el.held) set(e) }
  el.onpointerup = el.onpointercancel = () => { el.held = false }
}

// Films wait until the page itself is there.
const begin = f => { if (document.readyState === 'complete') setTimeout(f, 60); else addEventListener('load', () => setTimeout(f, 60), { once: true }) }

// Every demo has its keys, and may show itself once, until somebody takes over.
const demos = {}

// ---- the film
{
  const box = $('#player'), film = $('#film'), line = $('.line', box), speeds = [0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3, 4]
  let rested = false
  const draw = () => {
    const d = film.duration || 12
    $('u', line).style.transform = `scaleX(${film.currentTime / d})`
    line.ariaValueNow = Math.round(film.currentTime / d * 100)
    $('time', box).textContent = clock(film.currentTime); $('.all', box).textContent = clock(d)
  }
  const go = t => { const d = film.duration || 1; film.currentTime = (t + d) % d; draw() }
  const pace = by => { film.playbackRate = speeds[clamp(speeds.indexOf(film.playbackRate) + by, 0, speeds.length - 1)]; $('.rate', box).textContent = `${film.playbackRate}×`; say(box, `${film.playbackRate}×`) }
  const fill = () => {
    const from = box.getBoundingClientRect(), on = box.classList.toggle('wide'), to = box.getBoundingClientRect()
    root.style.overflow = on ? 'hidden' : ''
    if (moves) box.animate([{ transformOrigin: '0 0', transform: `translate(${from.x - to.x}px, ${from.y - to.y}px) scale(${from.width / to.width}, ${from.height / to.height})` }, { transformOrigin: '0 0', transform: 'none' }], { duration: 420, easing: 'cubic-bezier(.22,.8,.24,1)' })
    if (on) { box.focus({ preventScroll: true }); say(box, 'f again to go back') }
  }
  // The browser's own full screen, which not every browser has.
  const whole = () => { if (document.fullscreenElement) document.exitFullscreen(); else if (box.requestFullscreen) box.requestFullscreen().catch(() => {}); else fill() }
  const beat = () => { if (!film.paused) { draw(); requestAnimationFrame(beat) } }
  film.onplay = film.onpause = () => { box.classList.toggle('playing', !film.paused); beat() }
  film.onseeked = film.onloadedmetadata = draw
  demos.player = {
    keys: {
      ' ': () => { rested = !film.paused; if (rested) film.pause(); else film.play().catch(() => {}) },
      h: () => { go(film.currentTime - 5); say(box, '5 seconds back') }, l: () => { go(film.currentTime + 5); say(box, '5 seconds on') },
      '<': () => pace(-1), '>': () => pace(1), f: fill, F: whole,
    },
    seen: on => { if (!on) film.pause(); else if (moves && !rested) begin(() => { if (inView.get('player') && !rested) film.play().catch(() => {}) }) },
  }
  film.onloadeddata = () => box.classList.add('begun')
  film.onclick = () => press('player', ' ')
  pull(line, x => go(Math.min(x, .999) * (film.duration || 1)))
  addEventListener('keydown', e => { if (e.key === 'Escape' && box.classList.contains('wide')) fill() })
}

// ---- cutting
{
  const box = $('#cut'), view = $('.view', box), clips = all('.clip', box), gone = []
  let at = 0
  const left = () => clips.filter(c => !c.classList.contains('gone'))
  const draw = () => {
    const have = left(); at = clamp(at, 0, have.length - 1)
    clips.forEach(c => c.classList.toggle('on', c === have[at]))
    $('.len', box).textContent = `${have.length} scenes · ${have.reduce((n, c) => n + +c.dataset.s, 0).toFixed(1)} s`
    const old = $('img:last-of-type', view), src = $('img', have[at]).getAttribute('src')
    if (old.getAttribute('src') === src) return
    const one = old.cloneNode(); one.src = src; one.loading = 'eager'; old.after(one)
    const done = () => { if (one.previousElementSibling?.matches('img') && one.isConnected) all('img', view).filter(i => i !== one && i.compareDocumentPosition(one) & 4).forEach(i => i.remove()) }
    if (moves) one.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 260 }).onfinish = done; else done()
  }
  const cut = () => { const have = left(); if (have.length < 2) return say(box, 'One has to stay'); have[at].classList.add('gone'); gone.push(have[at]); draw(); say(box, 'Cut · u brings it back') }
  const undo = () => { const c = gone.pop(); if (!c) return say(box, 'Nothing to undo'); c.classList.remove('gone'); at = left().indexOf(c); draw(); say(box, 'Back again') }
  clips.forEach(c => { c.onclick = () => { taken('cut'); at = left().indexOf(c); draw() } })
  demos.cut = { keys: { h: () => { at--; draw() }, l: () => { at++; draw() }, dd: cut, d: null, u: undo }, show: async go => { for (const k of ['l', 'l', 'l', 'l', 'dd', 'l', 'dd', 'u']) { await wait(k.length > 1 || k === 'u' ? 900 : 480); if (!go()) return; press('cut', k, true) } } }
  draw()
}

// ---- one picture at a time
{
  const box = $('#fine'), big = $('.view canvas', box), low = $('.frames canvas', box), film = new Image(), N = 42, W = 900, H = 378, FIRST = 9027
  let at = 6, asked = false
  const draw = () => {
    $('.len', box).textContent = `Picture ${(FIRST + at).toLocaleString('en')}`
    if (!film.naturalWidth) return
    const one = (g, i, x, y, w, h) => g.drawImage(film, i % 6 * W, Math.floor(i / 6) * H, W, H, x, y, w, h)
    one(big.getContext('2d'), at, 0, 0, W, H)
    const k = fit(low), g = low.getContext('2d'), h = low.height, w = h * W / H, mid = low.width / 2
    g.clearRect(0, 0, low.width, h)
    for (let i = 0; i < N; i++) { const x = mid + (i - at - .5) * (w + 3 * k); if (x > -w && x < low.width) { g.globalAlpha = i === at ? 1 : .5; one(g, i, x, 0, w, h) } }
    g.globalAlpha = 1; g.strokeStyle = '#ff9d6c'; g.lineWidth = 2 * k; g.strokeRect(mid - w / 2 + k, k, w - 2 * k, h - 2 * k)
  }
  const to = i => { at = clamp(Math.round(i), 0, N - 1); draw() }
  film.onload = draw
  for (const el of [big, $('.frames', box)]) pull(el, x => { taken('fine'); to(x * (N - 1)) })
  demos.fine = { keys: { h: () => to(at - 1), l: () => to(at + 1) }, near: () => { if (!asked) { asked = true; film.src = 'assets/bloom.webp' } }, draw, show: async go => { await film.decode().catch(() => {}); for (let i = 0; i < 34; i++) { await wait(105); if (!go()) return; press('fine', 'l', true) } } }
  draw()
}

// ---- the dial
{
  const box = $('#pace'), film = $('video', box), dial = $('.dial', box), c = $('canvas', dial), LOW = Math.log(.05), HIGH = Math.log(100)
  const marks = [.05, .1, .25, .5, 1, 2, 5, 10, 25, 100], stops = [.05, .1, .25, .5, .75, 1, 1.25, 1.5, 2, 2.5, 3, 4, 6, 8, 10, 16, 25, 50, 100]
  let v = 1, shown = 1, busy = false
  const x = s => .03 + .94 * (Math.log(s) - LOW) / (HIGH - LOW), nice = s => s >= 10 ? Math.round(s) : s >= 1 ? Math.round(s * 10) / 10 : Math.round(s * 20) / 20 || .05
  const draw = () => {
    const k = fit(c), g = c.getContext('2d'), w = c.width, h = c.height
    g.clearRect(0, 0, w, h); g.font = `${11 * k}px Geist, sans-serif`; g.textAlign = 'center'
    for (let i = 0; i <= 96; i++) { const p = .03 + .94 * i / 96; g.fillStyle = p <= x(shown) ? '#ff9d6c' : '#ffffff40'; g.fillRect(p * w - k * .6, 6 * k, 1.2 * k, 9 * k) }
    g.fillStyle = '#a09b95'; for (const m of marks) g.fillText(m, x(m) * w, h - 8 * k)
    g.fillStyle = '#fff'; g.beginPath(); g.roundRect(x(shown) * w - 2 * k, 1 * k, 4 * k, 19 * k, 2 * k); g.fill()
  }
  const glide = () => { shown = Math.abs(Math.log(v / shown)) < .01 || !moves ? v : shown * Math.exp(Math.log(v / shown) * .2); draw(); busy = shown !== v; if (busy) requestAnimationFrame(glide) }
  const set = s => { v = clamp(s, .05, 100); film.playbackRate = clamp(v, .0625, 16); $('.len', box).textContent = `${v}×`; dial.ariaValueNow = v; if (!busy) { busy = true; requestAnimationFrame(glide) } }
  pull(dial, p => { taken('pace'); set(nice(Math.exp(LOW + clamp((p - .03) / .94) * (HIGH - LOW)))) })
  demos.pace = { keys: { h: () => set(stops.filter(s => s < v).pop() ?? .05), l: () => set(stops.find(s => s > v) ?? 100), '=': () => set(1) }, near: () => { film.preload = 'auto' }, draw, seen: on => { if (on && moves) film.play().then(() => { film.playbackRate = clamp(v, .0625, 16) }).catch(() => {}); else film.pause() }, show: async go => { for (const s of [2.5, 8, .25, 1]) { await wait(s === 2.5 ? 700 : 1500); if (!go()) return; set(s) } } }
  draw()
}

// ---- colour
{
  const box = $('#tint'), after = $('.after', box), split = $('.split', box), chips = all('.chips button', box)
  // The names are Kuro's. The page makes do with what a browser can mix.
  const looks = { none: 'none', noir: 'grayscale(1) contrast(1.35) brightness(.92)', silver: 'grayscale(1) contrast(.95) brightness(1.12)', faded: 'saturate(.62) contrast(.84) brightness(1.12)', amber: 'url(#amber)', cold: 'url(#cold) saturate(.9)', vivid: 'saturate(1.65) contrast(1.1)' }
  const names = Object.keys(looks)
  let look = 1, x = 50
  const worn = document.createElement('div'); worn.className = 'worn'; worn.ariaHidden = 'true'
  worn.append(...chips.map(c => { const s = document.createElement('span'); s.textContent = c.textContent; return s })); $('.chips', box).append(worn)
  // The window over the row goes to the one that is worn: gliding after a press, at once after a key.
  const place = now => { const c = chips[look], w = worn.offsetWidth, l = c.offsetLeft - worn.offsetLeft; worn.classList.toggle('now', !!now); worn.style.setProperty('--l', `${l}px`); worn.style.setProperty('--r', `${w - l - c.offsetWidth}px`) }
  const wear = (i, now) => { look = (i + names.length) % names.length; after.style.filter = looks[names[look]]; chips.forEach((c, n) => { c.ariaPressed = n === look }); place(now) }
  const at = p => { x = clamp(p, 0, 100); box.style.setProperty('--x', `${x}%`); split.ariaValueNow = Math.round(x) }
  const glide = async (to, ms, go) => { const from = x, t0 = performance.now(); for (;;) { const t = clamp((performance.now() - t0) / ms); at(from + (to - from) * t * t * (3 - 2 * t)); if (t === 1 || !go()) return; await new Promise(requestAnimationFrame) } }
  chips.forEach((c, i) => { c.onclick = () => { taken('tint'); wear(i) } })
  split.onpointerdown = e => { split.setPointerCapture(e.pointerId); taken('tint'); split.held = true }
  split.onpointermove = e => { if (split.held) { const r = box.getBoundingClientRect(); at((e.clientX - r.x) / r.width * 100) } }
  split.onpointerup = split.onpointercancel = () => { split.held = false }
  demos.tint = { keys: { h: () => at(x - 5), l: () => at(x + 5), t: () => wear(look + 1, true), '\\': () => at(x < 100 ? 100 : 50) }, show: async go => { await glide(18, 1300, go); if (!go()) return; await glide(50, 1100, go); for (const i of [4, 5, 1]) { await wait(1300); if (!go()) return; wear(i) } } }
  wear(1, true); at(50)
  document.fonts.ready.then(() => place(true)); new ResizeObserver(() => place(true)).observe($('.chips', box))
}

// ---- silences
{
  const box = $('#hushed'), wave = $('.wave', box)
  // Speech comes in runs, with a breath between: [how many bars, whether anybody speaks]
  const runs = [[9, 1], [5, 0], [13, 1], [7, 0], [8, 1], [4, 0], [15, 1], [8, 0], [10, 1], [5, 0], [7, 1]]
  let n = 0, quiet = 0
  for (const [len, on] of runs) for (let i = 0; i < len; i++, n++) {
    const b = document.createElement('i'); quiet += !on
    b.className = on ? '' : 's'; b.style.setProperty('--h', on ? (.18 + .82 * Math.abs(Math.sin(n * 1.7) * Math.cos(n * .61)) * Math.sin(Math.PI * (i + .8) / (len + .6))).toFixed(3) : .035); wave.append(b)
  }
  wave.style.setProperty('--n', n)
  const len = () => { $('.len', box).textContent = clock((n - (wave.classList.contains('gone') ? quiet : 0)) * .9) }
  demos.hushed = { keys: { Enter: async () => { wave.classList.add('found'); await wait(moves ? 520 : 0); if (wave.classList.contains('found')) { wave.classList.add('gone'); len() } }, u: () => { wave.classList.remove('found', 'gone'); len() } }, show: async go => { await wait(900); if (go()) press('hushed', 'Enter', true) } }
  len()
}

// ---- exporting
{
  const box = $('#out'), list = $('dl', box)
  const rows = [['Format', [['MP4', 'Plays everywhere'], ['MOV', 'For the Mac and iPhone'], ['MKV', 'Holds anything'], ['GIF', 'Small, moves, no sound'], ['M4A', 'Only the sound'], ['WAV', 'Only the sound, nothing lost'], ['FLAC', 'The sound, nothing lost, smaller']]], ['Quality', [['High', 'Looks like the film itself'], ['Good', 'Hard to tell apart'], ['Small', 'To send to somebody'], ['As it is', 'Copied, done at once']]], ['Size', [['As filmed', '2048 × 858'], ['1080p', ''], ['720p', ''], ['480p', '']]], ['No larger than', [['Any size', ''], ['8 MB', 'Made to fit'], ['25 MB', 'Made to fit'], ['100 MB', 'Made to fit']]], ['Codec', [['H.264', 'Plays everywhere'], ['HEVC', 'Smaller, for newer machines']]]]
  const has = i => { const f = rows[0][1][pick[0]][0]; return i === 0 || !['M4A', 'WAV', 'FLAC'].includes(f) && (f !== 'GIF' || i === 2 || i === 3) }
  const pick = rows.map(() => 0); let row = 0
  const draw = () => {
    list.replaceChildren(...rows.map(([name, may], i) => {
      const d = document.createElement('div'), dt = document.createElement('dt'), dd = document.createElement('dd'), s = document.createElement('span'), on = has(i)
      dt.textContent = name; dd.textContent = on ? may[pick[i]][0] : '–'; s.textContent = on ? may[pick[i]][1] : ''; dd.append(s); d.append(dt, dd)
      d.classList.toggle('on', i === row); if (!on) d.style.opacity = .4
      d.onclick = () => { taken('out'); if (row === i) turn(1); else { row = i; draw() } }
      return d
    }))
    $('.ext', box).textContent = '.' + rows[0][1][pick[0]][0].toLowerCase()
  }
  const turn = by => { if (has(row)) { const n = rows[row][1].length; pick[row] = (pick[row] + by + n) % n } draw() }, move = by => { row = (row + by + rows.length) % rows.length; draw() }
  demos.out = { keys: { j: () => move(1), k: () => move(-1), l: () => turn(1), h: () => turn(-1) }, show: async go => { for (const k of ['l', 'l', 'l', 'h', 'h', 'h', 'j', 'j', 'j', 'l', 'l']) { await wait(700); if (!go()) return; press('out', k, true) } } }
  draw()
}

// ---- keys, for the demo that is in the middle of the screen; and for the page
const used = new Set(), inView = new Map()
function taken(name) { used.add(name) }
function press(name, k, itself) {
  const d = demos[name], f = d.keys[k]
  if (!f) return false
  if (!itself) taken(name)
  f()
  for (const b of all(`.keysrow button`)) if (b.dataset.key === k && (b.closest('.demo')?.dataset.demo ?? b.parentElement.dataset.for) === name) { b.classList.add('hit'); setTimeout(() => b.classList.remove('hit'), 170) }
  return true
}
for (const b of all('[data-key]')) b.onclick = e => { press(b.closest('.demo')?.dataset.demo ?? b.parentElement.dataset.for, b.dataset.key); if (e.detail) b.blur() }
const current = () => {
  const held = document.activeElement?.closest?.('.demo')
  if (held && inView.get(held.dataset.demo)) return held.dataset.demo
  let best = '', near = innerHeight * .42
  for (const el of all('.demo')) { const r = el.getBoundingClientRect(), d = Math.abs(r.y + r.height / 2 - innerHeight / 2) + (el.matches('article:nth-child(2) *') ? 1 : 0); if (d < near) { near = d; best = el.dataset.demo } }
  return best
}
let last = ''
addEventListener('keydown', e => {
  if (e.metaKey || e.ctrlKey || e.altKey) return
  const on = document.activeElement, name = current(), wide = $('.player.wide')
  if ((e.key === ' ' || e.key === 'Enter') && on?.matches('button, a, summary')) return
  let k = { ArrowLeft: 'h', ArrowRight: 'l' }[e.key]
  if (k && !on?.closest('.demo')) return
  k ??= e.key
  if (k === 'd' && last === 'd') k = 'dd'
  const page = { j: .5, k: -.5 }[k], go = top => scrollTo({ top })
  // j and k belong to the page, unless a demo was chosen.
  if (name && (!page || on?.closest('.demo')) && (k !== ' ' || name === 'player') && press(name, k)) { last = ''; return e.preventDefault() }
  if (wide) return
  if (page) go(scrollY + page * innerHeight)
  else if (k === 'G') go(root.scrollHeight)
  else if (k === 'g' && last === 'g') { last = ''; return go(0) }
  last = k === 'g' || k === 'd' ? k : ''
})

const near = new IntersectionObserver(all => { for (const e of all) if (e.isIntersecting) { demos[e.target.dataset.demo].near?.(); near.unobserve(e.target) } }, { rootMargin: '900px' })
const seen = new IntersectionObserver(all => {
  for (const e of all) {
    const name = e.target.dataset.demo, d = demos[name], on = e.intersectionRatio > .45
    if (!!inView.get(name) === on) continue
    inView.set(name, on); d.seen?.(on)
    if (on && d.show && moves && !d.shown) { d.shown = true; d.show(() => inView.get(name) && !used.has(name)) }
  }
}, { threshold: [.4, .5] })
for (const el of all('.demo')) { near.observe(el); seen.observe(el) }
new ResizeObserver(() => { demos.fine.draw(); demos.pace.draw() }).observe(document.body)
document.fonts.ready.then(() => demos.pace.draw())

const up = new IntersectionObserver(all => { for (const e of all) if (e.isIntersecting) { e.target.classList.add('seen'); up.unobserve(e.target) } }, { threshold: .15 })
for (const el of all('.say, .part > .bench, .part > .screen, .two article, .shots, table, .last .screen')) { if (el.tagName !== 'TABLE') el.classList.add('rise'); up.observe(el) }

// ---- questions: beside a list there is always an answer, and the arrows go through it
{
  const box = $('.asked'), them = all('details', box), aside = matchMedia('(min-width: 861px)')
  const ask = (d, now) => { box.classList.toggle('now', !!now); d.open = true }
  for (const d of them) $('summary', d).onclick = e => { box.classList.toggle('now', !e.detail); if (aside.matches && d.open) e.preventDefault() }
  box.onkeydown = e => {
    const by = { ArrowDown: 1, ArrowUp: -1 }[e.key], i = them.indexOf(e.target.closest('summary')?.parentElement)
    if (!by || i < 0) return
    e.preventDefault(); const d = them[clamp(i + by, 0, them.length - 1)]; $('summary', d).focus(); if (aside.matches) ask(d, true)
  }
  aside.onchange = () => { if (aside.matches && !them.some(d => d.open)) ask(them[0], true) }
  const linked = () => { const d = them.find(d => '#' + d.id === location.hash); if (d) { ask(d); box.scrollIntoView({ block: 'center' }) } }
  addEventListener('hashchange', linked); $('.over a[href="#first"]').addEventListener('click', () => setTimeout(linked)); linked()
}

// The keys moved to a page of their own.
if (location.hash === '#keys') location.replace('/keys')
