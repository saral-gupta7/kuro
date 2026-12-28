const $ = (q, from = document) => from.querySelector(q), all = (q, from = document) => [...from.querySelectorAll(q)]
const still = matchMedia('(prefers-reduced-motion: reduce)').matches

// ---- the player
const box = $('#player'), film = $('#film'), said = $('.said'), line = $('.line'), glow = $('.glow')
const speeds = [0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3, 4]
const clock = t => `${Math.floor(t / 60)}:${String(Math.floor(t % 60)).padStart(2, '0')}`
let quiet, rested = false

function say(t) { said.textContent = t; said.classList.add('on'); clearTimeout(quiet); quiet = setTimeout(() => said.classList.remove('on'), 1100) }
function play(on) { rested = !on; if (on) film.play().catch(() => {}); else film.pause() }
function go(t) { const d = film.duration || 1; film.currentTime = (t + d) % d; draw() }

function pace(by) {
  const at = speeds.indexOf(film.playbackRate)
  film.playbackRate = speeds[Math.max(0, Math.min(speeds.length - 1, at + by))]
  $('.speed').textContent = `${film.playbackRate}×`
  say(`${film.playbackRate}×`)
}

// Grows from where it stands to the whole page, and back.
function fill() {
  const from = box.getBoundingClientRect()
  const on = box.classList.toggle('wide')
  document.documentElement.style.overflow = on ? 'hidden' : ''
  const to = box.getBoundingClientRect()
  if (!still) box.animate([
    { transformOrigin: '0 0', transform: `translate(${from.x - to.x}px, ${from.y - to.y}px) scale(${from.width / to.width}, ${from.height / to.height})` },
    { transformOrigin: '0 0', transform: 'none' }
  ], { duration: 420, easing: 'cubic-bezier(.22,.8,.24,1)' })
  if (on) { box.focus({ preventScroll: true }); say('f again to go back') }
}

const does = {
  ' ': () => { play(film.paused) },
  h: () => { go(film.currentTime - 3); say('3 seconds back') },
  l: () => { go(film.currentTime + 3); say('3 seconds on') },
  '<': () => pace(-1), '>': () => pace(1),
  F: () => { film.classList.toggle('turned'); say('Mirrored') },
  f: fill,
}
function press(k) {
  if (!does[k]) return false
  does[k]()
  for (const b of all('.try button')) if (b.dataset.key === k) { b.classList.add('hit'); setTimeout(() => b.classList.remove('hit'), 160) }
  return true
}
for (const b of all('[data-key]')) b.onclick = e => { press(b.dataset.key); if (e.detail) b.blur() }
film.onclick = () => press(' ')
film.onplay = film.onpause = () => box.classList.toggle('playing', !film.paused)

let seen = false
addEventListener('keydown', e => {
  if (e.metaKey || e.ctrlKey || e.altKey) return
  if (e.key === 'Escape' && box.classList.contains('wide')) return fill()
  // Only while the player is on the screen, so that Space scrolls elsewhere, and presses what is focused.
  const on = document.activeElement
  if (!seen || e.key === ' ' && on && on !== box && on.matches('button, a')) return
  if (press(e.key)) e.preventDefault()
})

const set = e => { const r = line.getBoundingClientRect(); go(Math.max(0, Math.min(.999, (e.clientX - r.x) / r.width)) * film.duration) }
line.onpointerdown = e => { line.setPointerCapture(e.pointerId); set(e); line.onpointermove = set }
line.onpointerup = line.onpointercancel = () => { line.onpointermove = null }

// The film's own light on what is round it, as in Kuro.
const lamps = [glow, $('.inner')].map(c => c.getContext('2d'))
let lit = 0
function draw() {
  const d = film.duration || 1
  $('u', line).style.transform = `scaleX(${film.currentTime / d})`
  line.ariaValueNow = Math.round(film.currentTime / d * 100)
  $('.foot time').textContent = clock(film.currentTime); $('.all').textContent = clock(film.duration || 0)
}
function tick(now) {
  if (!seen) return
  requestAnimationFrame(tick)
  if (film.readyState < 2) return
  if (!film.paused) draw()
  if (now - lit < 90) return
  lit = now
  for (const c of lamps) { c.globalAlpha = .3; c.drawImage(film, 0, 0, 12, 6) }
  glow.classList.add('lit')
}
film.onseeked = film.onloadedmetadata = draw
new IntersectionObserver(([e]) => {
  const was = seen; seen = e.isIntersecting
  if (seen && !was) { requestAnimationFrame(tick); if (!still && !rested) film.play().catch(() => {}) }
  if (!seen) film.pause()
}, { threshold: .25 }).observe($('.seat'))

// ---- what the keys do: goes on by itself until somebody takes over
const rows = all('.list li'), shots = all('.shots img')
let row = 0, turn
function show(i) { row = (i + rows.length) % rows.length; rows.forEach((r, n) => r.classList.toggle('on', n === row)); shots.forEach((s, n) => { if (n === (row + 1) % shots.length) s.loading = 'eager'; s.classList.toggle('on', n === row) }) }
rows.forEach((r, i) => { const b = $('button', r); b.onclick = () => { clearInterval(turn); turn = -1; show(i) } })
new IntersectionObserver(([e]) => {
  if (turn === -1 || still) return
  clearInterval(turn)
  if (e.isIntersecting) turn = setInterval(() => show(row + 1), 4200)
}, { threshold: .5 }).observe($('.shots'))

// ---- themes
const themes = [
  ['Kuro', 'kuro', '0b0b0d', '161619', 'f8f5f0', 'cfccc8', '8c8a8b', 'ff9d6c'],
  ['Comet Fall', 'comet', '101530', '1a2042', 'f3f1fb', 'cbcce4', '9094ba', 'f5a3b7'],
  ['Arrakis', 'arrakis', 'faf0e0', 'fff8ec', '33251a', '4f3e30', '7a6450', 'a84b12'],
  ['Hollow Kingdom', 'hollow', '0c1424', '162036', 'f0f6fc', 'c6d3e4', '8493ac', 'a9dcf5'],
  ['Spirit Railway', 'railway', 'f3f7f8', 'ffffff', '1e2c33', '3b4b53', '5f717a', 'b8392f'],
  ['Wisteria House', 'wisteria', '14111d', '1e1a2b', 'f2effa', 'cfc9e0', '9189a8', 'b79bff'],
  ['Kodama Wood', 'kodama', '0d1712', '17241c', 'eff6e8', 'c6d5c2', '869a86', 'b9de84'],
  ['Twin Suns', 'twin', '14121a', '1f1b26', 'f6eee4', 'd5cac4', '9c8f92', 'ffb066'],
]
const names = $('.names'), wall = $('.paintings'), root = document.documentElement
const paint = i => { if (!wall.children[i].src) wall.children[i].src = `assets/theme-${themes[i][1]}.jpg` }
function wear(i) {
  const t = themes[i]
  ;['ground', 'panel', 'strong', 'text', 'muted', 'accent'].forEach((n, k) => root.style.setProperty(`--${n}`, `#${t[k + 2]}`))
  root.classList.toggle('light', parseInt(t[2], 16) > 0x808080)
  $('meta[name=theme-color]').content = `#${t[2]}`
  paint(i)
  ;[...names.children].forEach((b, n) => { b.classList.toggle('on', n === i); b.ariaPressed = n === i })
  ;[...wall.children].forEach((p, n) => p.classList.toggle('on', n === i))
}
themes.forEach((t, i) => {
  const b = document.createElement('button'), p = new Image()
  b.textContent = t[0]; b.onclick = () => wear(i)
  b.onpointerenter = e => { if (e.pointerType === 'mouse') wear(i) }
  p.alt = ''; names.append(b); wall.append(p)
})
new IntersectionObserver(([e], o) => { if (e.isIntersecting) { o.disconnect(); themes.forEach((_, i) => paint(i)) } }, { rootMargin: '600px' }).observe(wall)
wear(0)

// ---- numbers
new IntersectionObserver(([e], o) => { if (e.isIntersecting) { o.disconnect(); e.target.classList.add('on') } }, { threshold: .4 }).observe($('.bars'))
