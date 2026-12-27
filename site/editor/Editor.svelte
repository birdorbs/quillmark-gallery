<!--
  One quill's document beside the page it prints, with the download, the pane switch and the strip of
  Quillmark App. The markup it replaces, the frame with the first page's picture, is `quillPage`'s in
  scripts/site.mjs, in the same classes of the package's preset, so the page does not move when the
  editor arrives. What the preset leaves to a site is in site.css.
-->
<script>
	import { tick } from 'svelte';
	import { WorkerEngine } from '@quillmark/wasm';
	import { loadSuite } from '@quillmark/fonts';
	import { createWorkspace, init, Preview, VisualEditor } from '@quillmark/svelte';
	import '@quillmark/svelte/preset';
	import { forgetPictures, keepDocument, keptDocument } from './kept.js';
	import { pictures } from './pictures.js';

	/** `quill`: the address of the .quill file. `older`: the version and address of each earlier one,
	 *  newest first. `markdown`: the example, which the editor opens on where
	 *  the reader has changed nothing. `name`: the quill's, which names what is kept and a download.
	 *  `images`: the address of each picture the example names. `page`: the picture of its first page. */
	const { quill: file, older, markdown, name, images, page } = $props();

	let editor = $state.raw();
	let preview = $state.raw();
	let ws = $state.raw();
	let now = $state.raw();
	/** The fields the editor marks. An entry it refused is not in the document, so the page prints the
	 *  value before it. */
	let marked = $state.raw([]);
	let failed = $state(false);
	/** Why the last file was not made. */
	let unmade = $state('');
	/** The reader's own document is on screen, and not the example. */
	let own = $state(false);
	/** Whether the browser took the document, and every picture added to it. */
	let documentKept = $state(true);
	let picturesKept = $state(true);
	const kept = $derived(documentKept && picturesKept);
	/** The document "Start over" took away, until the next edit. */
	let aside = $state.raw(null);
	/** A narrow screen shows one pane. The page leads, since it is what a visitor came to see. */
	let paged = $state(true);
	let formats = $state.raw();

	// One mount opens one quill, so its props are read once.
	// svelte-ignore state_referenced_locally
	const attachments = pictures(name, images, () => (picturesKept = false));
	const engine = loadSuite().then((fonts) => new WorkerEngine({ fonts }));
	let core;
	let quill;

	async function load(address) {
		const response = await fetch(address);
		if (!response.ok) throw new Error(`${address}: ${response.status}`);
		return core.Quill.fromBundle(new Uint8Array(await response.arrayBuffer()));
	}

	/** Reads what `doc` stored under the version it names, whose defaults fill the titles a document
	 *  from before Quillmark 0.155 left unset. */
	async function settle(doc) {
		const [, selector = ''] = doc.quillRef.split('@');
		if (`${quill.metadata.version}.`.startsWith(`${selector}.`)) return;
		const written = older.find(({ version }) => `${version}.`.startsWith(`${selector}.`));
		if (!written) return;
		const was = await load(written.quill);
		was.conform(doc);
		was.free();
	}

	/** The document `stored` holds, or the example where it is null or does not read. */
	async function read(stored) {
		own = false;
		if (stored !== null) {
			try {
				const doc = core.Document.fromStored(stored);
				await settle(doc);
				doc.setQuillRef(`${quill.metadata.name}@${quill.metadata.version}`);
				quill.conform(doc);
				own = true;
				return doc;
			} catch (error) {
				console.error(error);
			}
		}
		return quill.parse(markdown);
	}

	async function open(stored) {
		const doc = await read(stored);
		ws = createWorkspace({
			engine,
			quill,
			doc,
			attachments,
			editor: () => editor,
			preview: () => preview,
			onState: (next) => (now = next)
		});
		now = ws.state;
	}

	async function reopen(stored) {
		const last = ws;
		ws = undefined;
		marked = [];
		unmade = '';
		await last.dispose(tick);
		last.doc.free();
		await open(stored);
	}

	// svelte-ignore state_referenced_locally
	init()
		.then(async (loaded) => {
			core = loaded;
			quill = await load(file);
			const stored = keptDocument(name);
			await open(stored);
			forgetPictures(name, stored).catch(() => {});
		})
		.catch((error) => {
			console.error(error);
			failed = true;
		});

	/** The field to fix first, where the editor marks everything that is wrong. */
	const toFix = $derived(now?.refused.every((diagnostic) => diagnostic.path) ? marked[0] : undefined);
	/** What the strip over the page says, the gravest first. */
	const halt = $derived.by(() => {
		if (failed) return { said: 'The editor didn’t load', message: 'Reload the page to try again.' };
		if (!ws || !now) return undefined;
		if (now.status === 'trapped') return { said: 'The preview stopped', message: 'Reload the page to start it again.' };
		if (toFix) return { said: marked.length === 1 ? '1 field needs fixing' : `${marked.length} fields need fixing`, field: toFix };
		if (now.refused.length > 0) {
			return { said: now.session ? 'Couldn’t update the preview' : 'Couldn’t open the preview', message: now.refused[0].message };
		}
		if (now.status === 'paint-failed') return { said: 'Couldn’t draw the page' };
		if (unmade) return { said: 'Couldn’t download', message: unmade };
		if (!kept) return { said: 'Couldn’t save your changes', message: 'This browser has no room for them.' };
		return undefined;
	});
	/** The picture stands under the live page until that is drawn. It is the example's. */
	const opening = $derived(own ? 'none' : `url("${new URL(page.src, document.baseURI)}")`);

	let saving;
	function change(event) {
		own = true;
		aside = null;
		unmade = '';
		ws.editor.onChange(event);
		saving ??= setTimeout(save, 300);
	}

	function save() {
		if (!saving) return;
		clearTimeout(saving);
		saving = undefined;
		documentKept = keepDocument(name, ws.doc.toStored());
	}

	function startOver() {
		save();
		aside = ws.doc.toStored();
		documentKept = keepDocument(name, null);
		return reopen(null);
	}

	function putBack() {
		const stored = aside;
		aside = null;
		documentKept = keepDocument(name, stored);
		return reopen(stored);
	}

	async function fix() {
		paged = false;
		await tick();
		editor.focusField(toFix);
	}

	/** A click on the page puts the caret where it was printed from. */
	async function pick(at) {
		paged = false;
		await tick();
		ws.preview.onPick(at);
	}

	async function download(format) {
		if (formats?.matches(':popover-open')) formats.hidePopover();
		// A number or an equation half typed is written when its box is left.
		document.activeElement?.blur?.();
		await tick();
		if (toFix) return fix();
		unmade = '';
		try {
			const made = await ws.render(format);
			if (!made) return;
			const link = document.createElement('a');
			link.href = URL.createObjectURL(new Blob([made.bytes], { type: made.mimeType }));
			link.download = `${name}.${format}`;
			link.click();
			setTimeout(() => URL.revokeObjectURL(link.href));
		} catch (error) {
			unmade = error.diagnostics?.[0]?.message ?? error.message;
		}
	}

	/** Puts the formats under their caret, on the page and not the screen, so they scroll with it. */
	function place(event) {
		if (event.newState !== 'open') return;
		const at = formats.parentElement.getBoundingClientRect();
		formats.style.top = `${at.bottom + scrollY}px`;
		formats.style.right = `${document.documentElement.clientWidth - at.right}px`;
	}
</script>

<svelte:window onpagehide={save} />

<header class="qm-bar qm-head">
	<div class="qm-switch">
		<button
			class="qm-flip"
			type="button"
			role="switch"
			aria-label="Preview"
			aria-checked={paged}
			title={paged ? 'Show the editor' : 'Show the preview'}
			onclick={() => (paged = !paged)}
		>
			<span class="qm-flip-thumb"></span>
			<span class="qm-flip-cell">
				<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4zM14.5 5.5l3 3" /></svg>
			</span>
			<span class="qm-flip-cell">
				<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" /><circle cx="12" cy="12" r="3" /></svg>
			</span>
		</button>
	</div>
	<p class="editor-kept">
		{#if ws && aside !== null}
			<span>Back to the example.</span> <button type="button" onclick={putBack}>Undo</button>
		{:else if ws && own}
			{#if kept}<span>Saved in this browser.</span>{/if} <button type="button" onclick={startOver}>Start over</button>
		{/if}
	</p>
	<div class="qm-verbs">
		<div class="qm-pair">
			<button class="qm-control qm-lead" type="button" disabled={!now?.session} onclick={() => download('pdf')}>Download PDF</button>
			{#if now?.formats.includes('docx')}
				<button class="qm-control qm-lead qm-caret" type="button" popovertarget="formats" aria-label="More formats" disabled={!now.session}>
					<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 9l6 6 6-6" /></svg>
				</button>
				<div class="qm-dropdown" id="formats" popover="auto" bind:this={formats} onbeforetoggle={place}>
					<button class="qm-control" type="button" onclick={() => download('docx')}>Download Word</button>
				</div>
			{/if}
		</div>
	</div>
</header>
<div class="qm-split qm-seam" data-qm-show={paged ? 2 : 1}>
	<div>
		{#if ws && now}
			<VisualEditor
				bind:this={editor}
				class="qm-pane"
				doc={ws.doc}
				quill={ws.quill}
				diagnostics={now.diagnostics}
				{attachments}
				{...ws.editor}
				onChange={change}
				onFieldErrors={(fields) => (marked = fields)}
			/>
		{:else if !failed}
			<div class="editor-wait" role="status" aria-label="Loading the editor"><span></span></div>
		{/if}
	</div>
	<section class="qm-sheet" aria-label="Preview" style:--opening={opening}>
		<div role="status">
			{#if halt}
				<p class="qm-strip">
					{#if halt.field}
						<button type="button" onclick={fix}>{halt.said}</button>
					{:else}
						<span>{halt.said}</span>
					{/if}
					{#if halt.message}<span class="qm-status">{halt.message}</span>{/if}
				</p>
			{/if}
		</div>
		{#if ws && now?.session}
			<Preview bind:this={preview} session={now.session} {...ws.preview} onPick={pick} />
		{:else}
			<div class="editor-opening">
				<img src={page.src} width={page.width} height={page.height} alt={page.alt} hidden={own} />
			</div>
		{/if}
	</section>
</div>
