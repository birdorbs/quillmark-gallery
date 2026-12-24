// The pictures of the document on screen: the example's own, fetched from beside the page, and the
// ones a reader adds, held for as long as the page is open.

/** An attachment store over `shown`, the address of each picture the example names. */
export function pictures(shown) {
	const added = new Map();
	return {
		async store(file) {
			const bytes = new Uint8Array(await file.arrayBuffer());
			const png = bytes[0] === 0x89 && bytes[1] === 0x50;
			const jpeg = bytes[0] === 0xff && bytes[1] === 0xd8;
			if (!png && !jpeg) throw new Error('Only a PNG or JPEG image can be added.');
			const key = `images/${crypto.randomUUID().replaceAll('-', '')}.${png ? 'png' : 'jpg'}`;
			added.set(key, bytes);
			return key;
		},
		async get(key) {
			if (added.has(key)) return added.get(key);
			if (!Object.hasOwn(shown, key)) return undefined;
			const response = await fetch(shown[key]);
			return response.ok ? new Uint8Array(await response.arrayBuffer()) : undefined;
		}
	};
}
