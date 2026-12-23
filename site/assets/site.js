// The pages work without this file. It adds the switch between light and dark, the closing of the language menu, the marks
// that show what belongs together in a score and its file, the current place in the list at the right, the filter of the fields
// and the tabs of the comparison.
// Copyright the MuJSON authors; licence MIT or Apache-2.0.
const root = document.documentElement;
const all = (query, inside = document) => [...inside.querySelectorAll(query)];
root.classList.add('js');

// light and dark
const button = document.getElementById('theme'), system = matchMedia('(prefers-color-scheme: dark)');
const dark = () => root.dataset.theme ? root.dataset.theme === 'dark' : system.matches;
const name = () => { button.title = button.ariaLabel = dark() ? button.dataset.light : button.dataset.dark; button.classList.toggle('on', dark()); };
button.hidden = false;
button.onclick = () => {
  root.dataset.theme = dark() ? 'light' : 'dark';
  try { localStorage.setItem('theme', root.dataset.theme); } catch { /* the browser keeps nothing */ }
  name();
};
system.onchange = name;
name();

// the menu of the languages closes like other menus
const language = document.querySelector('.language');
document.addEventListener('click', event => { if (!language.contains(event.target)) language.open = false; });
language.onkeydown = event => { if (event.key === 'Escape' && language.open) { language.open = false; language.firstElementChild.focus(); } };

// what belongs together
const show = (group, link, source) => {
  all('.on', group).forEach(x => x.classList.remove('on'));
  all(`[data-link="${link}"]`, group).forEach(x => x.classList.add('on'));
  // Bring the matching lines into view inside the other files; the page itself stays still.
  all('pre', group).forEach(pre => {
    const found = all('.on', pre);
    if (pre === source || !found.length || pre.scrollHeight <= pre.clientHeight + 1) return;
    const box = pre.getBoundingClientRect(), places = found.map(x => x.getBoundingClientRect());
    const up = Math.min(...places.map(x => x.top)), down = Math.max(...places.map(x => x.bottom));
    if (up < box.top) pre.scrollTop += up - box.top - 30;
    else if (down > box.bottom) pre.scrollTop += Math.min(up - box.top - 30, down - box.bottom + 30);
  });
};
const point = event => {
  const target = event.target.closest?.('.link [data-link]');
  if (target) show(target.closest('.link'), target.dataset.link, target.closest('pre'));
};
for (const kind of ['pointerover', 'focusin', 'click']) document.addEventListener(kind, point);

// the list at the right: the heading that is being read
const places = all('.inside a').map(a => [a, document.getElementById(decodeURIComponent(a.hash.slice(1)))]);
if (places.length) {
  let held = -1;  // where a click in the list came to rest
  const reading = () => {
    if (Math.abs(scrollY - held) < 3) return;
    held = -1;
    let at = 0;
    places.forEach(([, heading], i) => { if (heading.getBoundingClientRect().top < 120) at = i; });
    if (scrollY > 0 && innerHeight + scrollY >= root.scrollHeight - 2) at = places.length - 1;
    choose(at);
  };
  const choose = at => places.forEach(([a], i) => {
    if (i !== at) return a.removeAttribute('aria-current');
    a.setAttribute('aria-current', 'true');
    const list = a.parentElement, top = a.offsetTop - list.offsetTop;
    if (top < list.scrollTop || top > list.scrollTop + list.clientHeight - 40) list.scrollTop = top - list.clientHeight / 2;
  });
  places.forEach(([a], i) => a.addEventListener('click', () => requestAnimationFrame(() => { held = scrollY; choose(i); })));
  document.addEventListener('scroll', reading, {passive: true});
  reading();
}

// the filter of the fields
const find = document.getElementById('find');
if (find) {
  find.parentElement.hidden = false;
  find.oninput = () => {
    const words = find.value.trim().toLowerCase();
    let shown = 0;
    all('dl.index').forEach(list => {
      let here = 0;
      all(':scope > div', list).forEach(row => {
        const record = row.querySelector('dt').textContent.toLowerCase().includes(words);
        let any = record;
        all('dd a', row).forEach(a => { const hit = record || a.textContent.toLowerCase().includes(words); a.hidden = !hit; any ||= hit; });
        row.hidden = !any;
        here += any;
      });
      list.hidden = list.previousElementSibling.hidden = !here;
      shown += here;
    });
    document.querySelector('.nothing').hidden = shown > 0;
  };
}

// the tabs of the comparison
const picks = all('.pick a');
if (picks.length) {
  const sections = picks.map(a => document.getElementById(a.hash.slice(1)));
  let format = 'xml';
  const choose = (tabs, tab) => tabs.forEach(x => { x.setAttribute('aria-selected', x === tab); x.tabIndex = x === tab ? 0 : -1; });
  const setFormat = value => {
    format = value;
    sections.forEach(section => {
      all('.tabs button', section).forEach(x => { x.setAttribute('aria-selected', x.dataset.format === format); x.tabIndex = x.dataset.format === format ? 0 : -1; });
      all('[data-pane]', section).forEach(pane => { pane.hidden = pane.dataset.pane !== format; });
    });
  };
  const open = i => {
    choose(picks, picks[i]);
    sections.forEach((section, k) => { section.hidden = k !== i; });
    const section = sections[i];
    if (!section.querySelector('.on')) show(section, 'n1');
  };
  picks[0].parentElement.setAttribute('role', 'tablist');
  picks.forEach((a, i) => {
    a.setAttribute('role', 'tab');
    a.setAttribute('aria-controls', sections[i].id);
    sections[i].setAttribute('role', 'tabpanel');
    a.onclick = event => { event.preventDefault(); open(i); history.replaceState(null, '', a.hash); };
  });
  sections.forEach(section => {
    const tabs = document.createElement('div');
    tabs.className = 'tabs';
    tabs.setAttribute('role', 'tablist');
    all('[data-pane]', section).forEach(pane => {
      const tab = document.createElement('button');
      tab.type = 'button';
      tab.setAttribute('role', 'tab');
      tab.dataset.format = pane.dataset.pane;
      tab.textContent = pane.querySelector('h3').textContent;
      tab.onclick = () => setFormat(tab.dataset.format);
      tabs.append(tab);
    });
    section.querySelector('.other').prepend(tabs);
  });
  document.addEventListener('keydown', event => {
    const step = {ArrowRight: 1, ArrowLeft: -1}[event.key], list = event.target.closest('[role=tablist]');
    if (!step || !list) return;
    const tabs = all('[role=tab]', list), next = tabs[(tabs.indexOf(event.target) + step + tabs.length) % tabs.length];
    next.click();
    next.focus();
  });
  setFormat(format);
  open(Math.max(0, picks.findIndex(a => a.hash === location.hash)));
}
