// openproject-thematiq: the fixed main menu, and the views of the open module as pills on its page.
//
// Core renders the submenu of the open module in the menu: links to default and saved views, often in a Turbo
// frame that loads when it is on screen. The menu hides it (stylesheets/shell/30-fixed-menu.css). This script
// loads that frame and draws the same links as pills under the page title. The links, their names, their order
// and which one is selected stay core's, so a view someone saves becomes a pill as soon as core lists it.
//
// "Save as pill" opens core's own "Save as". The name, the rights and the saving are core's.
// A submenu that is no list of links (the filters of Activity, the pages of the wiki) moves into a panel.
// So does the filter that Roadmap puts under the menu; its links to the versions become pills.
//
// The texts come from window.thematiqProjectMenuTexts, which the page sets from the locale file.
(() => {
  const SHOWN = 10;
  const FIXED = '#main-menu ul.menu_root.thematiq-nav-fixed';
  const NO_LINKS = '[role="tree"], opce-filterable-tree, form';

  const text = (key, values = {}) => {
    const template = (window.thematiqProjectMenuTexts || {})[key] || '';
    return Object.keys(values).reduce((result, name) => result.replace(`%{${name}}`, values[name]), template);
  };

  const el = (tag, className, content) => {
    const node = document.createElement(tag);
    if (className) { node.className = className; }
    if (content) { node.textContent = content; }
    return node;
  };

  // The row of the open module, when it has a submenu.
  const openRow = () => [...document.querySelectorAll(`${FIXED} > li[data-name]`)].find((row) => (
    row.querySelector(':scope > ul.main-menu--children') && row.querySelector(':scope > .main-item-wrapper > a.selected')
  ));

  // What a page puts under the menu: only Roadmap does, with a filter and a list of its versions.
  const underMenu = () => {
    const sidebar = document.querySelector(`#main-menu:has(${FIXED.replace('#main-menu ', '')}) #sidebar`);
    return sidebar && (sidebar.classList.contains('thematiq-nav-moved') || sidebar.querySelector(':scope > form')) ? sidebar : null;
  };

  // The lists of links: the submenu of the open module, or the filters core puts in the menu of Notifications.
  const sourceLists = () => {
    const open = openRow();
    return [...(open ? open.querySelectorAll(':scope > ul.main-menu--children') : document.querySelectorAll('.thematiq-nav-source > ul'))];
  };

  const isSaved = (href) => /[?&]query_id=\d+/.test(href);

  // Core's groups with their links. A plain menu child (Project settings, Administration) has no group.
  const groupsOf = (lists) => {
    const groups = [];
    const add = (label, links) => {
      const entries = links.map((link) => ({
        href: link.getAttribute('href'),
        name: (link.querySelector('.op-submenu--item-title, .op-menu--item-title .ellipsis') || link).textContent.trim(),
        selected: link.classList.contains('selected'),
        count: link.querySelector('.Counter:not([hidden])')?.textContent.trim() || '',
        mark: link.querySelector('.op-submenu--item-title svg'),
        // The browser finds the version "Sprint 1" by its anchor, Turbo does not: it takes the anchor undecoded.
        reload: Boolean(link.hash || link.closest('[data-turbo="false"]')),
      })).filter((entry) => entry.href && entry.name);
      if (entries.length > 0) { groups.push({ label, entries }); }
    };

    const under = underMenu();
    if (under) { add(under.querySelector(':scope > h3')?.textContent.trim() || '', [...under.querySelectorAll(':scope > a')]); }
    lists.forEach((list) => {
      add('', [...list.querySelectorAll(':scope > li:not(.partial) > a')]);
      list.querySelectorAll('.op-submenu--items').forEach((items) => {
        const title = items.parentElement.querySelector(':scope > .op-submenu--title');
        add(title ? title.textContent.trim() : '', [...items.querySelectorAll('a.op-submenu--item-action')]);
      });
    });
    return groups;
  };

  // Where the pills go: under the page title. Angular pages get their title later; the observer tries again.
  const place = (row) => {
    const partitioned = document.querySelector('.work-packages-partitioned-query-space--container > .toolbar-container');
    if (partitioned) { return row.parentElement === partitioned || partitioned.append(row); }

    // Some pages have their title in #content-body, others in #content-header above it.
    const content = document.getElementById('content');
    const header = content?.querySelector('.PageHeader');
    const title = header ? (header.closest('turbo-frame') || header.closest('page-header') || header) : content?.querySelector('.toolbar-container');
    if (!title) { return row.remove(); }
    // The tabs of one page belong to that page, so the views of the module go above them.
    const tabs = header?.querySelector(':scope > .PageHeader-tabNavBar');
    if (tabs) { return tabs.previousElementSibling === row || tabs.before(row); }
    return title.nextElementSibling === row || title.after(row);
  };

  // Core's own "Save as": a link on the Projects page, an entry of the "More" menu on work package views.
  const saveAction = () => {
    const link = document.querySelector('#content-body a[href*="project_queries/new"]');
    if (link) { return () => link.click(); }

    const more = document.getElementById('work-packages-settings-button');
    if (!more) { return null; }
    return () => {
      more.click();
      // The menu fills in its own time, longer on a busy machine: look for the entry until it is there, two seconds at most.
      const label = window.I18n?.t('js.toolbar.settings.save_as');
      const choose = (triesLeft) => {
        const entry = [...document.querySelectorAll('.op-context-menu--overlay a, .op-context-menu--overlay button')]
          .find((item) => item.textContent.trim() === label);
        if (entry) { entry.click(); } else if (triesLeft > 0) { window.setTimeout(choose, 50, triesLeft - 1); }
      };
      window.setTimeout(choose, 50, 40);
    };
  };

  const pillOf = (entry) => {
    const pill = el('a', 'thematiq-views__pill', entry.name);
    pill.href = entry.href;
    if (entry.reload) { pill.dataset.turbo = 'false'; }
    if (entry.selected) { pill.setAttribute('aria-current', 'page'); }
    if (entry.mark) { pill.append(entry.mark.cloneNode(true)); }
    if (entry.count) { pill.append(el('span', 'Counter', entry.count)); }
    return pill;
  };

  let drawn = '';
  let showAll = false;

  const draw = (row, groups, canSave) => {
    const signature = JSON.stringify([groups.map((group) => [group.label, group.entries.map((e) => [e.href, e.name, e.selected, e.count])]), canSave, showAll]);
    if (row.childElementCount > 0 && signature === drawn) { return; }
    drawn = signature;
    row.querySelectorAll(':scope > :not(.thematiq-views__panel)').forEach((node) => node.remove());

    const fragment = document.createDocumentFragment();
    const total = groups.reduce((sum, group) => sum + group.entries.length, 0);
    let position = 0;
    let firstHidden = null;
    groups.forEach((group) => {
      const box = el('div', 'thematiq-views__group');
      box.setAttribute('role', 'group');
      if (group.label) { box.setAttribute('aria-label', group.label); }
      group.entries.forEach((entry) => {
        position += 1;
        // A saved view and the current one always show.
        if (!showAll && position > SHOWN && !entry.selected && !isSaved(entry.href)) { firstHidden ||= entry.href; return; }
        box.append(pillOf(entry));
      });
      if (box.childElementCount > 0) { fragment.append(box); }
    });

    if (firstHidden) {
      const all = el('button', 'thematiq-views__pill thematiq-views__pill--quiet', text('show_all', { count: total }));
      all.type = 'button';
      all.addEventListener('click', () => {
        showAll = true;
        sync();
        [...row.querySelectorAll('a')].find((pill) => pill.getAttribute('href') === firstHidden)?.focus();
      });
      fragment.append(all);
    }
    if (canSave) {
      const save = el('button', 'thematiq-views__pill thematiq-views__pill--save', text('save_view'));
      save.type = 'button';
      save.addEventListener('click', () => saveAction()?.());
      fragment.append(save);
    }
    row.prepend(fragment);
  };

  const panelFor = (list, row) => {
    const panel = el('details', 'thematiq-views__panel');
    panel.append(el('summary', 'thematiq-views__pill', text(list.matches('form') || list.querySelector('form') ? 'filters' : 'pages')));
    const body = el('div', 'thematiq-views__panel-body');
    body.append(list);
    panel.append(body);
    row.append(panel);
  };

  function sync() {
    document.querySelectorAll(`${FIXED} > li > .main-item-wrapper > a, ${FIXED} > li > a`).forEach((link) => {
      if (link.classList.contains('selected')) { link.setAttribute('aria-current', 'page'); } else { link.removeAttribute('aria-current'); }
      // The rail of icons shows no names, so each icon has its name as a tooltip.
      if (!link.title) { link.title = (link.querySelector('.ellipsis') || link).textContent.trim(); }
    });

    let row = document.querySelector('.thematiq-views');
    const lists = sourceLists();
    // One work package on its own page is not a list: no views there.
    const under = underMenu();
    if ((lists.length === 0 && !under && !row) || document.querySelector('.work-packages--show-view')) { row?.remove(); return; }

    if (!row) {
      row = el('nav', 'thematiq-views');
      row.setAttribute('aria-label', text('views'));
      row.dataset.testSelector = 'thematiq-views';
    }

    lists.forEach((list) => {
      // A frame loads when it is on screen, and this one never is.
      list.querySelectorAll('turbo-frame[loading="lazy"]').forEach((frame) => frame.setAttribute('loading', 'eager'));
      if (list.querySelector(NO_LINKS)) { panelFor(list, row); }
    });

    const filter = under?.querySelector(':scope > form');
    if (filter) { panelFor(filter, row); }
    under?.classList.add('thematiq-nav-moved');

    draw(row, groupsOf(lists.filter((list) => !row.contains(list))), Boolean(saveAction()));
    if (row.childElementCount > 0) { place(row); } else { row.remove(); }
  }

  let queued = false;
  const queue = () => {
    if (queued) { return; }
    queued = true;
    window.requestAnimationFrame(() => {
      queued = false;
      sync();
    });
  };

  // Core closes a collapsed menu once Angular is up. Doing it here too keeps the menu from opening first.
  if (window.innerWidth >= 1012 && window.OpenProject?.guardedLocalStorage('openProject-mainMenuCollapsed') === 'true') {
    document.querySelectorAll('.can-hide-navigation').forEach((node) => node.classList.add('hidden-navigation'));
  }

  sync();

  // The body is new on each Turbo visit, so the observer follows it. The listeners are bound once.
  window.thematiqViewsObserver?.disconnect();
  window.thematiqViewsObserver = new MutationObserver(queue);
  window.thematiqViewsObserver.observe(document.body, { childList: true, subtree: true });

  if (window.thematiqProjectMenu) { return; }
  window.thematiqProjectMenu = true;
  document.addEventListener('turbo:frame-load', queue);
  document.addEventListener('turbo:load', queue);
})();
