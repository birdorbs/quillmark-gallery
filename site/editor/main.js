// The live editor of a quill's page, in place of the picture the page is served with. The page
// says in `#opening` what to open: see `quillPage` in scripts/site.mjs.
import { mount } from 'svelte';
import Editor from './Editor.svelte';

const target = document.getElementById('editor');
const opening = JSON.parse(document.getElementById('opening').textContent);
target.replaceChildren();
mount(Editor, { target, props: opening });
