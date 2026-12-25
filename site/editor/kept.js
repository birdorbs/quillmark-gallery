// What a reader changes, kept in this browser: one document for each quill, by the quill's name, and
// the pictures added to it. The document is in localStorage, which a page on its way out can still
// write to, and the pictures are in IndexedDB, which has room for them.

const PREFIX = 'quillmark-gallery:';
const STORE = 'pictures';

/** `Document.toStored()` of the document kept for `name`, or null. */
export function keptDocument(name) {
	try {
		return localStorage.getItem(PREFIX + name);
	} catch {
		return null;
	}
}

/** Keeps `stored` for `name`, or with null forgets it. Answers whether the browser took it. */
export function keepDocument(name, stored) {
	try {
		if (stored === null) localStorage.removeItem(PREFIX + name);
		else localStorage.setItem(PREFIX + name, stored);
		return true;
	} catch {
		return false;
	}
}

let opening;
function database() {
	opening ??= new Promise((resolve, reject) => {
		const request = indexedDB.open('quillmark-gallery', 1);
		request.onupgradeneeded = () => request.result.createObjectStore(STORE);
		request.onsuccess = () => {
			request.result.onclose = () => (opening = undefined);
			resolve(request.result);
		};
		request.onerror = () => reject(request.error);
	}).catch((error) => {
		opening = undefined;
		throw error;
	});
	return opening;
}

async function run(mode, act) {
	const transaction = (await database()).transaction(STORE, mode);
	return new Promise((resolve, reject) => {
		const request = act(transaction.objectStore(STORE));
		transaction.oncomplete = () => resolve(request.result);
		transaction.onabort = () => reject(transaction.error);
	});
}

export const keptPicture = (name, key) => run('readonly', (store) => store.get([name, key]));

export const keepPicture = (name, key, bytes) => run('readwrite', (store) => store.put(bytes, [name, key]));

/** Forgets the pictures of `name` that `stored`, its document or null, does not hold. */
export async function forgetPictures(name, stored) {
	const keys = await run('readonly', (store) => store.getAllKeys(IDBKeyRange.bound([name], [name, []])));
	for (const key of keys) if (!stored?.includes(key[1])) await run('readwrite', (store) => store.delete(key));
}
