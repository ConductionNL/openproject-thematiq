// The tabs of the bar with Launchpad as the start page: drag an app from the app menu onto the bar to pin it, drag a tab
// off the bar to remove it, drag a tab along the bar to move it. By keyboard: Alt+P on an app or a tab, and Alt with an arrow key moves a tab. The same
// gestures as in Thematiq for Nextcloud. Each change is saved for the person who made it (Thematiq::TabsController).
(function () {
  "use strict";

  if (window.thematiqTabsLive) { return; }
  window.thematiqTabsLive = true;

  var START = 6; // px before a press is a drag
  var MAX = window.thematiqTabs.max;
  var TEXTS = window.thematiqTabs.texts;
  var drag = null;
  var ghost = null;
  var swallowUntil = 0;
  var saving = Promise.resolve();
  var saved = null;

  function row() { return document.querySelector(".thematiq-app-row[data-thematiq-tabs-url]"); }
  function tabs() { var r = row(); return r ? Array.prototype.slice.call(r.querySelectorAll("a[data-thematiq-tab]")) : []; }
  function keys() { return tabs().map(function (a) { return a.getAttribute("data-thematiq-tab"); }); }
  function tile(key) { return document.querySelector('#thematiq-switcher [data-thematiq-app="' + key + '"]'); }
  function tabOf(key) { return tabs().filter(function (a) { return a.getAttribute("data-thematiq-tab") === key; })[0]; }
  function nameOf(key) { var t = tile(key); return t ? t.getAttribute("data-thematiq-tab-name") : key; }
  function fill(text, values) {
    return Object.keys(values).reduce(function (all, name) { return all.split("%{" + name + "}").join(values[name]); }, text);
  }

  // In the menu, where everyone can read it, while that is open: the page behind a modal dialog is silent.
  function say(message) {
    var dialog = document.getElementById("thematiq-switcher");
    var note = dialog && dialog.open ? dialog.querySelector("[data-thematiq-tabs-note]") : document.getElementById("thematiq-tabs-live");
    if (!note) {
      note = document.createElement("div");
      note.id = "thematiq-tabs-live";
      note.className = "sr-only";
      note.setAttribute("role", "status");
      document.body.appendChild(note);
    }
    note.textContent = message;
  }

  // A tab like the ones Shell::TopBar draws, from the app in the menu.
  function build(key) {
    var app = tile(key);
    if (!app) { return null; }
    var item = document.createElement("li");
    var link = document.createElement("a");
    link.href = app.href;
    link.className = "thematiq-app-row--item";
    link.setAttribute("data-thematiq-tab", key);
    ["data-allow-external-link", "data-thematiq-same-tab", "aria-current"].forEach(function (name) {
      if (app.hasAttribute(name)) { link.setAttribute(name, app.getAttribute(name)); }
    });
    var name = document.createElement("span");
    name.className = "thematiq-app-row--name";
    name.textContent = nameOf(key);
    link.appendChild(name);
    item.appendChild(link);
    return item;
  }

  function show(list) {
    var bar = row();
    if (!bar) { return; }
    var items = list.map(function (key) { var a = tabOf(key); return a ? a.parentNode : build(key); }).filter(Boolean);
    bar.replaceChildren.apply(bar, items);
    fold();
  }

  // A tab that does not fit wraps under the row, where the row hides it. Then the keyboard skips it too.
  function fold() {
    var bar = row();
    if (!bar) { return; }
    var bottom = bar.getBoundingClientRect().bottom;
    tabs().forEach(function (a) { a.inert = bottom > 0 && a.getBoundingClientRect().top >= bottom - 1; });
  }

  // One request after the other, so the last change is the one that stays. A refused change goes back.
  function save(before) {
    var wanted = keys();
    if (saved === null) { saved = before; }
    saving = saving.then(function () {
      var token = document.querySelector('meta[name="csrf-token"]');
      return fetch(row().getAttribute("data-thematiq-tabs-url"), {
        method: "POST",
        credentials: "same-origin",
        keepalive: true,
        headers: { "Content-Type": "application/json", Accept: "application/json", "X-CSRF-Token": token ? token.content : "" },
        body: JSON.stringify({ tabs: wanted }),
      }).then(function (response) {
        if (!response.ok || response.redirected) { throw new Error(String(response.status)); }
        saved = wanted;
      });
    }).catch(function () {
      if (keys().join() === wanted.join()) { show(saved); }
      say(TEXTS.failed);
    });
  }

  // The bar may have changed in Nextcloud, or in another tab, while this page was out of sight.
  var checked = 0;
  function refresh() {
    if (document.visibilityState !== "visible" || drag || !row() || Date.now() - checked < 1000) { return; }
    checked = Date.now();
    var before = keys().join();
    saving = saving.then(function () {
      return fetch(row().getAttribute("data-thematiq-tabs-url"), { credentials: "same-origin", headers: { Accept: "application/json" } });
    }).then(function (response) { return response.ok && !response.redirected ? response.json() : null; }).then(function (answer) {
      if (!answer || !Array.isArray(answer.tabs) || drag || keys().join() !== before || answer.tabs.join() === before) { return; }
      show(answer.tabs);
      saved = keys();
    }).catch(function () { /* the bar stays as it is */ });
  }

  function change(next, message) {
    var before = keys();
    show(next);
    save(before);
    say(message);
  }

  function pin(key) {
    var now = keys();
    if (now.indexOf(key) !== -1) { return; }
    if (now.length >= MAX) { say(TEXTS.full); return; }
    change(now.concat([key]), fill(TEXTS.pinned, { app: nameOf(key) }));
  }

  function unpin(key) {
    change(keys().filter(function (other) { return other !== key; }), fill(TEXTS.unpinned, { app: nameOf(key) }));
  }

  function move(key, by) {
    var now = keys();
    var from = now.indexOf(key);
    var to = from + by;
    if (from === -1 || to < 0 || to >= now.length) { return; }
    now.splice(from, 1);
    now.splice(to, 0, key);
    change(now, fill(TEXTS.moved, { app: nameOf(key), place: to + 1, total: now.length }));
    tabOf(key).focus();
  }

  // The tab follows the pointer along the bar: it goes after every other tab whose middle lies left of the pointer.
  function place(element, x) {
    var item = element.parentNode;
    var next = tabs().filter(function (a) {
      if (a === element || a.inert) { return false; }
      var box = a.getBoundingClientRect();
      return box.left + box.width / 2 > x;
    })[0];
    var before = next ? next.parentNode : null;
    if (item.nextElementSibling !== before) { row().insertBefore(item, before); }
  }

  function inside(element, event) {
    if (!element) { return false; }
    var box = element.getBoundingClientRect();
    return event.clientX >= box.left && event.clientX <= box.right && event.clientY >= box.top && event.clientY <= box.bottom;
  }

  // The app under the pointer, over the open menu: a popover is in the same layer as a modal dialog.
  function chip(event, hint) {
    if (!ghost) {
      ghost = document.createElement("div");
      ghost.className = "thematiq-launchpad--ghost";
      ghost.setAttribute("aria-hidden", "true");
      var name = document.createElement("strong");
      name.textContent = nameOf(drag.key);
      ghost.append(name, document.createElement("span"));
      document.body.appendChild(ghost);
      if (ghost.showPopover) { ghost.setAttribute("popover", "manual"); ghost.showPopover(); }
    }
    ghost.lastChild.textContent = hint;
    ghost.lastChild.hidden = !hint;
    ghost.style.left = Math.min(event.clientX + 12, window.innerWidth - ghost.offsetWidth - 8) + "px";
    ghost.style.top = event.clientY + 12 + "px";
  }

  function slot(on) {
    var bar = row();
    var drop = bar && bar.querySelector(".thematiq-launchpad--drop");
    if (on && bar && !drop) {
      drop = document.createElement("li");
      drop.className = "thematiq-launchpad--drop";
      drop.setAttribute("aria-hidden", "true");
      bar.appendChild(drop);
    } else if (!on && drop) { drop.remove(); }
  }

  function endDrag() {
    drag.element.removeAttribute("data-thematiq-dragging");
    document.documentElement.classList.remove("thematiq-launchpad--moving");
    slot(false);
    if (ghost) { ghost.remove(); ghost = null; }
    drag = null;
  }

  document.addEventListener("pointerdown", function (event) {
    if (event.button !== 0 || event.pointerType === "touch" || !event.target.closest || !row()) { return; }
    var element = event.target.closest("#thematiq-switcher [data-thematiq-app], .thematiq-app-row a[data-thematiq-tab]");
    if (!element) { return; }
    var fromBar = element.hasAttribute("data-thematiq-tab");
    drag = { element: element, fromBar: fromBar, key: element.getAttribute(fromBar ? "data-thematiq-tab" : "data-thematiq-app"),
             x: event.clientX, y: event.clientY, moved: false, before: keys() };
  });

  // The browser's own drag of a link would take the pointer away.
  document.addEventListener("dragstart", function (event) { if (drag) { event.preventDefault(); } });

  document.addEventListener("pointermove", function (event) {
    if (!drag) { return; }
    if (!drag.moved) {
      if (Math.abs(event.clientX - drag.x) + Math.abs(event.clientY - drag.y) < START) { return; }
      drag.moved = true;
      drag.element.setAttribute("data-thematiq-dragging", "");
      document.documentElement.classList.add("thematiq-launchpad--moving");
    }
    var over = inside(document.querySelector(".op-app-header"), event);
    if (drag.fromBar) {
      if (over) { place(drag.element, event.clientX); }
      chip(event, over ? "" : TEXTS.remove);
      return;
    }
    var pinned = keys().indexOf(drag.key) !== -1;
    var full = !pinned && keys().length >= MAX;
    slot(over && !pinned && !full);
    chip(event, !over || pinned ? "" : full ? TEXTS.full : TEXTS.drop);
  });

  document.addEventListener("pointerup", function (event) {
    if (!drag) { return; }
    var done = drag;
    if (!done.moved) { drag = null; return; }
    endDrag();
    swallowUntil = Date.now() + 300;
    var over = inside(document.querySelector(".op-app-header"), event);
    if (done.fromBar && !over) { show(done.before); unpin(done.key); }
    if (done.fromBar && over && keys().join() !== done.before.join()) {
      fold();
      save(done.before);
      say(fill(TEXTS.moved, { app: nameOf(done.key), place: keys().indexOf(done.key) + 1, total: keys().length }));
    }
    if (!done.fromBar && over) { pin(done.key); }
  });

  function cancel() {
    if (!drag) { return; }
    var done = drag;
    endDrag();
    if (done.fromBar && done.moved) { show(done.before); }
  }
  document.addEventListener("pointercancel", cancel);

  // The click that ends a drag opens nothing and closes nothing.
  window.addEventListener("click", function (event) {
    if (Date.now() < swallowUntil) { event.preventDefault(); event.stopImmediatePropagation(); }
    swallowUntil = 0;
  }, true);

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && drag && drag.moved) {
      event.preventDefault();
      swallowUntil = Date.now() + 5000; // the button is still down: its click comes later
      cancel();
      return;
    }
    if (!event.altKey || event.ctrlKey || event.metaKey || !event.target.closest || !row()) { return; }
    var app = event.target.closest("#thematiq-switcher [data-thematiq-app]");
    var tab = event.target.closest(".thematiq-app-row a[data-thematiq-tab]");
    var step = { ArrowLeft: -1, ArrowUp: -1, ArrowRight: 1, ArrowDown: 1 }[event.key];
    if (event.code === "KeyP" && app) {
      event.preventDefault();
      var key = app.getAttribute("data-thematiq-app");
      if (keys().indexOf(key) === -1) { pin(key); } else { unpin(key); }
    } else if (event.code === "KeyP" && tab) {
      event.preventDefault();
      var all = tabs();
      var next = all[all.indexOf(tab) + 1] || all[all.indexOf(tab) - 1] || document.getElementById("dialog-show-thematiq-switcher");
      unpin(tab.getAttribute("data-thematiq-tab"));
      if (next) { next.focus(); }
    } else if (step && tab) {
      event.preventDefault();
      move(tab.getAttribute("data-thematiq-tab"), step);
    }
  });

  document.addEventListener("visibilitychange", refresh);
  window.addEventListener("pageshow", function (event) { if (event.persisted) { refresh(); } });
  window.addEventListener("resize", fold);
  document.addEventListener("turbo:load", fold);
  window.addEventListener("load", fold);
  fold();
})();
