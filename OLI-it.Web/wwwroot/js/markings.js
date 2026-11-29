// Magic Match marking panel: confirmation for removals and a lazy, read-only Wortraum explorer.
// Opening an item only reads (GET /markings/wortraum). Marking is an explicit owner-only form POST,
// validated again on the server.
(function () {
    'use strict';

    document.addEventListener('submit', function (event) {
        const form = event.target.closest('form[data-confirm]');
        if (form && !window.confirm(form.dataset.confirm)) event.preventDefault();
    });

    document.querySelectorAll('[data-marking-explorer]').forEach(initExplorer);

    function initExplorer(root) {
        const start = root.querySelector('[data-explorer-start]');
        const tree = root.querySelector('[data-explorer-root]');
        const canEdit = root.dataset.canEdit === 'true';
        const tokenInput = root.querySelector('[data-explorer-token] input[name="__RequestVerificationToken"]');
        if (!start || !tree) return;
        tree.hidden = true;

        start.addEventListener('click', function () {
            const open = start.getAttribute('aria-expanded') === 'true';
            start.setAttribute('aria-expanded', String(!open));
            start.textContent = open ? 'Browse the Wortraum' : 'Hide the Wortraum';
            tree.hidden = open;
            if (!open && !tree.dataset.loaded) {
                tree.dataset.loaded = 'true';
                load(tree, { type: 'root' });
            }
        });

        function load(container, params) {
            const query = new URLSearchParams({ kind: root.dataset.kind, owner: root.dataset.owner });
            Object.entries(params).forEach(([key, value]) => { if (value) query.set(key, value); });
            container.setAttribute('aria-busy', 'true');
            container.textContent = 'Loading…';
            return fetch('/markings/wortraum?' + query.toString(), { headers: { Accept: 'application/json' } })
                .then(response => { if (!response.ok) throw new Error(String(response.status)); return response.json(); })
                .then(data => { container.textContent = ''; container.appendChild(renderList(data)); })
                .catch(() => { container.textContent = 'This part of the Wortraum could not be loaded.'; })
                .finally(() => container.removeAttribute('aria-busy'));
        }

        function renderList(data) {
            const list = document.createElement('ul');
            list.className = 'explorer-list';
            list.setAttribute('aria-label', data.title);
            if (!data.items.length) {
                const empty = document.createElement('li');
                empty.className = 'explorer-empty';
                empty.textContent = 'Nothing further here.';
                list.appendChild(empty);
            }
            data.items.forEach(item => list.appendChild(renderItem(item)));
            return list;
        }

        function renderItem(item) {
            const li = document.createElement('li');
            li.className = 'explorer-item explorer-item--' + item.kind;
            const row = document.createElement('div');
            row.className = 'explorer-row';
            li.appendChild(row);

            let children = null;
            if (item.opens) {
                const toggle = document.createElement('button');
                toggle.type = 'button';
                toggle.className = 'explorer-toggle';
                toggle.setAttribute('aria-expanded', 'false');
                toggle.textContent = item.name;
                if (item.description) toggle.title = item.description;
                const opensHint = document.createElement('span');
                opensHint.className = 'explorer-opens';
                opensHint.textContent = (item.opens === 'baum' ? ' → Baum ' : ' → Netz ') + (item.opensName || '');
                toggle.appendChild(opensHint);
                row.appendChild(toggle);

                children = document.createElement('div');
                children.className = 'explorer-children';
                children.hidden = true;
                toggle.addEventListener('click', function () {
                    const open = toggle.getAttribute('aria-expanded') === 'true';
                    toggle.setAttribute('aria-expanded', String(!open));
                    children.hidden = open;
                    if (!open && !children.dataset.loaded) {
                        children.dataset.loaded = 'true';
                        load(children, {
                            type: item.opens,
                            guid: item.opensGuid,
                            anchor: item.opens === 'baum' ? item.anchor : ''
                        });
                    }
                });
            } else {
                const name = document.createElement('span');
                name.className = 'explorer-name';
                name.textContent = item.name;
                if (item.description) name.title = item.description;
                row.appendChild(name);
            }

            const kind = document.createElement('span');
            kind.className = 'explorer-kind';
            kind.textContent = item.kind === 'zweig' ? 'Zweig' : 'Knoten';
            row.appendChild(kind);

            item.marks.forEach(mark => {
                const chip = document.createElement('span');
                chip.className = 'weight-badge weight-' + (/^\d\d$/.test(mark.weight) ? mark.weight : 'other');
                chip.textContent = mark.weight.length === 2 ? mark.weight[0] + '-' + mark.weight[1] : mark.weight;
                chip.title = mark.verb + ': ' + mark.meaning;
                chip.setAttribute('aria-label', 'Marked ' + chip.textContent + ' ' + mark.verb);
                row.appendChild(chip);
            });

            if (item.markedInside > 0) {
                const inside = document.createElement('span');
                inside.className = 'explorer-inside';
                inside.textContent = '(' + item.markedInside + ')';
                inside.setAttribute('aria-label', item.markedInside + ' markings further inside');
                row.appendChild(inside);
            }

            if (canEdit && item.markable && item.marks.length === 0 && tokenInput) {
                row.appendChild(markForm(item));
            }

            if (children) li.appendChild(children);
            return li;
        }

        function markForm(item) {
            const form = document.createElement('form');
            form.method = 'post';
            form.action = root.dataset.postUrl;
            form.className = 'explorer-mark';
            const fields = { __RequestVerificationToken: tokenInput.value, knoten: item.anchor, returnUrl: root.dataset.returnUrl };
            if (item.kind === 'zweig') fields.zweig = item.guid;
            Object.entries(fields).forEach(([name, value]) => {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = name;
                input.value = value;
                form.appendChild(input);
            });
            const button = document.createElement('button');
            button.type = 'submit';
            button.className = 'btn btn-sm btn-outline-primary';
            button.textContent = 'Mark';
            const hidden = document.createElement('span');
            hidden.className = 'visually-hidden';
            hidden.textContent = ' ' + item.name;
            button.appendChild(hidden);
            form.appendChild(button);
            return form;
        }
    }
})();
