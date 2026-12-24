// PNG files read, shrunk and written small, for the pictures the site and the README show.

import { deflateSync, inflateSync } from 'node:zlib';

const SIGNATURE = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

const CRC = Uint32Array.from({ length: 256 }, (_, n) => {
	let c = n;
	for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
	return c;
});
const crc = (bytes) => {
	let c = 0xffffffff;
	for (const byte of bytes) c = CRC[(c ^ byte) & 0xff] ^ (c >>> 8);
	return (c ^ 0xffffffff) >>> 0;
};
function chunk(type, body) {
	const head = Buffer.alloc(4);
	head.writeUInt32BE(body.length);
	const named = Buffer.concat([Buffer.from(type, 'latin1'), body]);
	const tail = Buffer.alloc(4);
	tail.writeUInt32BE(crc(named));
	return Buffer.concat([head, named, tail]);
}

function encode({ width, height }, type, channels, before, write) {
	const header = Buffer.alloc(13);
	header.writeUInt32BE(width, 0);
	header.writeUInt32BE(height, 4);
	header.set([8, type, 0, 0, 0], 8);
	const rows = Buffer.alloc((width * channels + 1) * height);
	for (let y = 0, at = 0, pixel = 0; y < height; y++) {
		at++;
		for (let x = 0; x < width; x++, pixel++, at += channels) write(rows, at, pixel);
	}
	return Buffer.concat([
		SIGNATURE,
		chunk('IHDR', header),
		...before,
		chunk('IDAT', deflateSync(rows, { level: 9 })),
		chunk('IEND', Buffer.alloc(0))
	]);
}

/** An opaque RGBA raster as the bytes of a PNG, every pixel kept. */
export function png(image) {
	const { data } = image;
	return encode(image, 2, 3, [], (rows, at, pixel) => {
		rows[at] = data[pixel * 4];
		rows[at + 1] = data[pixel * 4 + 1];
		rows[at + 2] = data[pixel * 4 + 2];
	});
}

/** The variance of a box of colours along its widest channel, with the mean to part it at. */
function spread(colours) {
	let weight = 0;
	const sum = [0, 0, 0];
	const square = [0, 0, 0];
	for (const { rgb, count } of colours) {
		weight += count;
		for (let k = 0; k < 3; k++) {
			sum[k] += rgb[k] * count;
			square[k] += rgb[k] * rgb[k] * count;
		}
	}
	const errors = square.map((value, k) => value - (sum[k] * sum[k]) / weight);
	const error = Math.max(...errors);
	const channel = errors.indexOf(error);
	return { colours, weight, mean: sum.map((value) => value / weight), error, channel };
}

/**
 * An opaque RGBA raster as the bytes of a PNG of at most 256 colours, about a third the size of
 * `png`. A page of text and flat colour holds few enough that the difference is not seen.
 */
export function smallPng(image) {
	const { data, width, height } = image;
	const counts = new Map();
	const keyAt = (pixel) => (data[pixel * 4] << 16) | (data[pixel * 4 + 1] << 8) | data[pixel * 4 + 2];
	for (let pixel = 0; pixel < width * height; pixel++) {
		const key = keyAt(pixel);
		counts.set(key, (counts.get(key) ?? 0) + 1);
	}
	const boxes = [spread([...counts].map(([key, count]) => ({ key, count, rgb: [key >> 16, (key >> 8) & 255, key & 255] })))];
	while (boxes.length < 256) {
		let widest = 0;
		for (let i = 1; i < boxes.length; i++) if (boxes[i].error > boxes[widest].error) widest = i;
		const { colours, mean, error, channel } = boxes[widest];
		if (error < 1e-6) break;
		const low = colours.filter(({ rgb }) => rgb[channel] <= mean[channel]);
		const high = colours.filter(({ rgb }) => rgb[channel] > mean[channel]);
		if (low.length === 0 || high.length === 0) break;
		boxes.splice(widest, 1, spread(low), spread(high));
	}
	const palette = Buffer.alloc(boxes.length * 3);
	const indexOf = new Map();
	boxes.forEach(({ colours, weight, mean }, i) => {
		// A flat colour keeps its exact value: paper stays white.
		const most = colours.reduce((a, b) => (b.count > a.count ? b : a));
		palette.set(most.count * 2 > weight ? most.rgb : mean.map(Math.round), i * 3);
		for (const { key } of colours) indexOf.set(key, i);
	});
	return encode(image, 3, 1, [chunk('PLTE', palette)], (rows, at, pixel) => {
		rows[at] = indexOf.get(keyAt(pixel));
	});
}

/** The raster of a PNG as quillmark writes one: 8 bits a channel, RGB or RGBA, not interlaced. */
export function readPng(bytes) {
	let header;
	const packed = [];
	for (let at = SIGNATURE.length; at < bytes.length; ) {
		const length = bytes.readUInt32BE(at);
		const type = bytes.toString('latin1', at + 4, at + 8);
		const body = bytes.subarray(at + 8, at + 8 + length);
		if (type === 'IHDR') header = body;
		if (type === 'IDAT') packed.push(body);
		at += length + 12;
	}
	const [width, height] = [header.readUInt32BE(0), header.readUInt32BE(4)];
	const channels = { 2: 3, 6: 4 }[header[9]];
	if (header[8] !== 8 || !channels || header[12] !== 0) throw new Error('a PNG of a kind this script does not read');
	const rows = inflateSync(Buffer.concat(packed));
	const stride = width * channels;
	const data = new Uint8ClampedArray(width * height * 4).fill(255);
	let above = new Uint8Array(stride);
	for (let y = 0; y < height; y++) {
		const filter = rows[y * (stride + 1)];
		const line = rows.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1));
		for (let i = 0; i < stride; i++) {
			const left = i < channels ? 0 : line[i - channels];
			const up = above[i];
			if (filter === 1) line[i] += left;
			else if (filter === 2) line[i] += up;
			else if (filter === 3) line[i] += (left + up) >> 1;
			else if (filter === 4) {
				const corner = i < channels ? 0 : above[i - channels];
				const [a, b, c] = [Math.abs(up - corner), Math.abs(left - corner), Math.abs(left + up - 2 * corner)];
				line[i] += a <= b && a <= c ? left : b <= c ? up : corner;
			}
		}
		for (let x = 0; x < width; x++) {
			for (let k = 0; k < 3; k++) data[(y * width + x) * 4 + k] = line[x * channels + k];
			if (channels === 4 && line[x * 4 + 3] !== 255) throw new Error('a page picture that is not opaque');
		}
		above = line;
	}
	return { width, height, data };
}

/** A raster `by` times smaller each way, each pixel the mean of the square it replaces. */
export function shrink(image, by) {
	const width = Math.floor(image.width / by);
	const height = Math.floor(image.height / by);
	const data = new Uint8ClampedArray(width * height * 4).fill(255);
	for (let y = 0; y < height; y++) {
		for (let x = 0; x < width; x++) {
			for (let k = 0; k < 3; k++) {
				let sum = 0;
				for (let j = 0; j < by; j++) for (let i = 0; i < by; i++) sum += image.data[((y * by + j) * image.width + x * by + i) * 4 + k];
				data[(y * width + x) * 4 + k] = sum / (by * by);
			}
		}
	}
	return { width, height, data };
}
