<!--
  One quill's document, the ways to write it beside the page it prints, as quillmark.dev's front page
  draws them. The markup it replaces, the frame with the first page's picture, is `quillPage`'s in
  scripts/site.mjs, and site.css draws both, so the page does not move when the editor arrives.
-->
<script>
	import { tick } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { WorkerEngine } from '@quillmark/wasm';
	import { loadSuite } from '@quillmark/fonts';
	import { createWorkspace, init, Preview, VisualEditor } from '@quillmark/svelte';
	import { forgetPictures, keepDocument, keptDocument } from './kept.js';
	import { pictures } from './pictures.js';

	/** `quill`: the address of the .quill file. `markdown`: the example, which the editor opens on where
	 *  the reader has changed nothing. `name`: the quill's, which names what is kept and a download.
	 *  `images`: the address of each picture the example names. `page`: the picture of its first page. */
	const { quill: file, markdown, name, images, page } = $props();

	const VIEWS = ['Editor', 'Markdown', 'JSON'];
	let view = $state('Editor');
	/** A narrow screen shows one pane at a time. The page leads, since it is what a visitor came to see. */
	const narrow = new MediaQuery('max-width: 50rem');
	let paged = $state(true);
	const options = $derived(narrow.current ? [...VIEWS, 'Preview'] : VIEWS);
	const shown = $derived(narrow.current && paged ? 'Preview' : view);
	const tabs = $state({});
	/** The document as the Markdown or JSON on screen. */
	let text = $state('');

	let editor = $state.raw();
	let preview = $state.raw();
	let ws = $state.raw();
	let now = $state.raw();
	/** The workspace whose page is on screen: the last one until its successor's is ready. */
	let standing = $state.raw();
	let session = $state.raw();
	let failed = $state(false);
	/** Why the text does not read, or a file was not made. */
	let refusal = $state('');
	/** The reader's own document is on screen, and not the example. */
	let own = $state(false);
	let kept = $state(true);
	/** The document "Start over" took away, until the next edit. */
	let aside = $state.raw(null);

	// One mount opens one quill, so its props are read once.
	// svelte-ignore state_referenced_locally
	const attachments = pictures(name, images, () => (kept = false));
	const engine = loadSuite().then((fonts) => new WorkerEngine({ fonts }));
	let core;
	let quill;

	const said = (error) => error.diagnostics?.[0]?.message ?? error.message;

	/** Puts `doc` on screen, the page before it staying until its own is ready. */
	function take(doc) {
		const last = ws;
		const made = createWorkspace({
			engine,
			quill,
			doc,
			attachments,
			editor: () => (made === ws ? editor : undefined),
			preview: () => (made === standing ? preview : undefined),
			onState: (next) => {
				if (made === ws) now = next;
				if (made === ws && next.session && made !== standing) {
					const before = standing;
					standing = made;
					session = next.session;
					if (before) drop(before);
				} else if (made === standing && next.status === 'trapped') session = undefined;
			}
		});
		ws = made;
		now = made.state;
		if (last && last !== standing) drop(last);
	}

	const drop = (old) => old.dispose(tick).then(() => old.doc.free());

	/** The document `stored` holds, or the example where it is null or does not read. */
	function read(stored) {
		own = false;
		if (stored !== null) {
			try {
				const doc = core.Document.fromStored(stored);
				// It names the version it was written for, and only the newest is here.
				doc.setQuillRef(ref());
				quill.conform(doc);
				own = true;
				return doc;
			} catch (error) {
				console.error(error);
			}
		}
		return quill.parse(markdown);
	}

	const ref = () => `${quill.metadata.name}@${quill.metadata.version}`;

	// svelte-ignore state_referenced_locally
	Promise.all([
		init(),
		fetch(file).then((response) => {
			if (!response.ok) throw new Error(`${file}: ${response.status}`);
			return response.arrayBuffer();
		})
	])
		.then(([loaded, bytes]) => {
			core = loaded;
			quill = core.Quill.fromBundle(new Uint8Array(bytes));
			const stored = keptDocument(name);
			take(read(stored));
			forgetPictures(name, stored).catch(() => {});
		})
		.catch((error) => {
			console.error(error);
			failed = true;
		});

	const problem = $derived(
		failed
			? 'The editor didn’t load. Reload the page to try again.'
			: now?.status === 'trapped'
				? 'The page stopped updating. Reload to start it again.'
				: refusal || now?.refused[0]?.message
	);
	/** The editor marks a warning on its own field; the text has no place for one. */
	const warning = $derived(view === 'Editor' ? undefined : now?.diagnostics[0]?.message);
	/** The picture stands under the live page until that is drawn. It is the example's. */
	const opening = $derived(own ? 'none' : `url("${new URL(page.src, document.baseURI)}")`);
	const formats = $derived(now?.formats ?? []);
	const ready = $derived(!!now?.session && !problem);

	let timer;
	function edited() {
		own = true;
		aside = null;
		refusal = '';
		clearTimeout(timer);
		timer = setTimeout(settle, 300);
	}

	/** Reads the text on screen, and keeps the document in this browser. */
	function settle() {
		if (!timer) return;
		clearTimeout(timer);
		timer = undefined;
		if (view !== 'Editor') {
			try {
				take(view === 'JSON' ? quill.fromAuthoring(JSON.parse(text)) : quill.parse(text));
			} catch (error) {
				refusal = said(error);
				return;
			}
		}
		kept = keepDocument(name, ws.doc.toStored());
	}

	const spell = () =>
		view === 'JSON' ? JSON.stringify(quill.toAuthoring(ws.doc), null, 2) : ws.doc.toMarkdown().replace(/^\$(id: .*|kind: main)\n/gm, '');

	function reopen(stored) {
		refusal = '';
		take(read(stored));
		if (view !== 'Editor') text = spell();
	}

	function startOver() {
		settle();
		aside = ws.doc.toStored();
		keepDocument(name, null);
		reopen(null);
	}

	function putBack() {
		const stored = aside;
		aside = null;
		kept = keepDocument(name, stored);
		reopen(stored);
	}

	function choose(next) {
		settle();
		paged = next === 'Preview';
		if (paged || next === view || !ws) return;
		refusal = '';
		view = next;
		if (view !== 'Editor') text = spell();
	}

	async function stepped(event) {
		const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
		if (!step) return;
		event.preventDefault();
		choose(options[(options.indexOf(shown) + step + options.length) % options.length]);
		await tick();
		tabs[shown]?.focus();
	}

	/** The preview holds the handler it mounts with, and outlives a workspace. */
	const onError = (error) => standing.preview.onError(error);

	/** A click on the page puts the caret where it was printed from. */
	async function pick(at) {
		choose('Editor');
		await tick();
		ws.preview.onPick(at);
	}

	async function download(format) {
		// A number or an equation half typed is written when its box is left.
		document.activeElement?.blur?.();
		settle();
		try {
			const made = await ws.render(format);
			if (!made) return;
			const link = document.createElement('a');
			link.href = URL.createObjectURL(new Blob([made.bytes], { type: made.mimeType }));
			link.download = `${name}.${format}`;
			link.click();
			setTimeout(() => URL.revokeObjectURL(link.href));
		} catch (error) {
			refusal = said(error);
		}
	}
</script>

<svelte:window onpagehide={settle} />

<div class="editor-bar">
	<div class="editor-track" role="tablist" aria-label="Ways to write the document" style:--options={options.length}>
		<span class="editor-thumb" style:translate="{options.indexOf(shown) * 100}% 0"></span>
		{#each options as way (way)}
			<button
				bind:this={tabs[way]}
				class={{ page: way === 'Preview' }}
				type="button"
				role="tab"
				id="way-{way}"
				aria-selected={shown === way}
				aria-controls={way === 'Preview' ? 'page' : 'way'}
				tabindex={shown === way ? 0 : -1}
				onclick={() => choose(way)}
				onkeydown={stepped}
				aria-label={way}
			>
				{#if !narrow.current}
					{way}
				{:else if way === 'Editor'}
					<svg viewBox="0 0 16 16" width="18" height="18" aria-hidden="true"><path d="m10.5 3 2.5 2.5L5.5 13 2.5 13.5 3 10.5ZM9 4.5 11.5 7" /></svg>
				{:else if way === 'Preview'}
					<svg viewBox="0 0 16 16" width="18" height="18" aria-hidden="true"><path d="M1.5 8S4 3.5 8 3.5 14.5 8 14.5 8 12 12.5 8 12.5 1.5 8 1.5 8Z" /><circle cx="8" cy="8" r="2" /></svg>
				{:else}
					{way === 'Markdown' ? 'MD' : way}
				{/if}
			</button>
		{/each}
	</div>
	<div class={['editor-downloads', !ready && 'off']} role="group" aria-label="Download">
		<svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true"><path d="M8 2.5v7.5m-3.25-3L8 10.25 11.25 7M3 13.5h10" /></svg>
		<div class="editor-formats">
			<button type="button" disabled={!ready} onclick={() => download('pdf')} aria-label="Download PDF">PDF</button>
			{#if formats.includes('docx')}
				<button type="button" disabled={!ready} onclick={() => download('docx')} aria-label="Download Word">Word</button>
			{/if}
		</div>
	</div>
</div>
<div class={['editor-panes', shown === 'Preview' && 'paged']}>
	<div class="editor-way" id="way" role="tabpanel" aria-labelledby="way-{view}">
		<div class="editor-surface">
			{#if view !== 'Editor'}
				<textarea bind:value={text} oninput={edited} spellcheck="false" autocapitalize="off" autocomplete="off" aria-label="The document, as {view}"></textarea>
			{:else if ws && now}
				{#key ws}
					<VisualEditor
						bind:this={editor}
						class="qm-pane"
						doc={ws.doc}
						quill={ws.quill}
						diagnostics={now.diagnostics}
						{attachments}
						{...ws.editor}
						onChange={(change) => {
							ws.editor.onChange(change);
							edited();
						}}
					/>
				{/key}
			{:else if !failed}
				<div class="editor-wait" role="status" aria-label="Loading the editor"><span></span></div>
			{/if}
		</div>
		<p class={['editor-said', problem && 'refused']} role="status">{problem || warning}</p>
	</div>
	<section class={['editor-page', problem && 'stale']} id="page" aria-label="The rendered page" style:--opening={opening}>
		{#if session}
			<Preview bind:this={preview} {session} onPick={pick} {onError} />
		{:else}
			<img src={page.src} width={page.width} height={page.height} alt={page.alt} hidden={own} />
		{/if}
	</section>
</div>
{#if own || aside !== null}
	<p class="editor-kept">
		{#if aside !== null}
			Back to the example. <button type="button" onclick={putBack}>Undo</button>
		{:else}
			{kept ? 'Saved in this browser.' : 'This browser couldn’t save your changes.'}
			<button type="button" onclick={startOver}>Start over</button>
		{/if}
	</p>
{/if}
