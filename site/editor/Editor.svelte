<!--
  One quill's document, the editor beside the page it prints. The markup it replaces, the frame with
  the first page's picture, is `quillPage`'s in scripts/site.mjs, and site.css draws both, so the page
  does not move when the editor arrives.
-->
<script>
	import { tick } from 'svelte';
	import { WorkerEngine } from '@quillmark/wasm';
	import { loadSuite } from '@quillmark/fonts';
	import { createWorkspace, init, Preview, VisualEditor } from '@quillmark/svelte';
	import { pictures } from './pictures.js';

	/** `quill`: the address of the .quill file. `markdown`: the document it opens on. `name`: what a
	 *  download is called. `images`: the address of each picture the document names. `page`: the
	 *  picture of its first page. */
	const { quill: file, markdown, name, images, page } = $props();

	let editor = $state.raw();
	let preview = $state.raw();
	let ws = $state.raw();
	let now = $state.raw();
	let failed = $state(false);
	let refusal = $state('');
	let edited = $state(false);
	/** Which pane a narrow screen shows. The page leads, since it is what a visitor came to see. */
	let shown = $state('page');

	// One mount opens one document, so its props are read once.
	// svelte-ignore state_referenced_locally
	const attachments = pictures(images);
	const engine = loadSuite().then((fonts) => new WorkerEngine({ fonts }));

	// svelte-ignore state_referenced_locally
	Promise.all([
		init(),
		fetch(file).then((response) => {
			if (!response.ok) throw new Error(`${file}: ${response.status}`);
			return response.arrayBuffer();
		})
	])
		.then(([{ Quill }, bytes]) => {
			const quill = Quill.fromBundle(new Uint8Array(bytes));
			ws = createWorkspace({
				engine,
				quill,
				doc: quill.parse(markdown),
				attachments,
				editor: () => editor,
				preview: () => preview,
				onState: (next) => (now = next)
			});
			now = ws.state;
		})
		.catch((error) => {
			console.error(error);
			failed = true;
		});

	const said = $derived(
		failed
			? 'The editor didn’t load. Reload the page to try again.'
			: now?.status === 'trapped'
				? 'The page stopped updating. Reload to start it again.'
				: (now?.refused[0]?.message ?? refusal)
	);
	/** The picture stands under the live page until that is drawn. An edit makes it out of date. */
	const opening = $derived(edited ? 'none' : `url("${new URL(page.src, document.baseURI)}")`);
	const formats = $derived(now?.session ? now.formats : []);

	function change(event) {
		edited = true;
		refusal = '';
		ws.editor.onChange(event);
	}

	/** A click on the page puts the caret where it was printed from. */
	async function pick(at) {
		shown = 'edit';
		await tick();
		ws.preview.onPick(at);
	}

	async function download(format) {
		// A number or an equation half typed is written when its box is left.
		document.activeElement?.blur?.();
		try {
			const made = await ws.render(format);
			if (!made) return;
			const link = document.createElement('a');
			link.href = URL.createObjectURL(new Blob([made.bytes], { type: made.mimeType }));
			link.download = `${name}.${format}`;
			link.click();
			setTimeout(() => URL.revokeObjectURL(link.href));
			edited = false;
		} catch (error) {
			refusal = error.diagnostics?.[0]?.message ?? error.message;
		}
	}
</script>

<!-- Nothing typed here is kept, so the browser asks before it lets the page go. -->
<svelte:window onbeforeunload={(event) => edited && event.preventDefault()} />

<div class="editor-bar">
	<div class="editor-switch" role="group" aria-label="Show">
		<button type="button" aria-pressed={shown === 'edit'} onclick={() => (shown = 'edit')}>Edit</button>
		<button type="button" aria-pressed={shown === 'page'} onclick={() => (shown = 'page')}>Page</button>
	</div>
	<p class="editor-said" role="status">{said}</p>
	<div class="editor-downloads">
		{#if formats.includes('docx')}
			<button type="button" onclick={() => download('docx')}>Word</button>
		{/if}
		<button class="lead" type="button" disabled={!formats.includes('pdf')} onclick={() => download('pdf')}>Download PDF</button>
	</div>
</div>
<div class="editor-panes" data-shown={shown}>
	<div class="editor-form">
		{#if ws && now}
			<VisualEditor bind:this={editor} class="qm-pane" doc={ws.doc} quill={ws.quill} diagnostics={now.diagnostics} {attachments} {...ws.editor} onChange={change} />
		{:else if !failed}
			<p class="editor-wait">Loading the editor…</p>
		{/if}
	</div>
	<div class="editor-page" style:--opening={opening}>
		{#if now?.session}
			<Preview bind:this={preview} session={now.session} {...ws.preview} onPick={pick} />
		{:else}
			<img src={page.src} width={page.width} height={page.height} alt={page.alt} />
		{/if}
	</div>
</div>
