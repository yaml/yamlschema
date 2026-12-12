import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';

const assets = new URL('../docs/assets/editor/', import.meta.url);
const wasm = readFileSync(new URL('ysd.wasm', assets));

for (const worker of ['schema-worker.js', 'roundtrip-worker.js']) {
  const listeners = new Map();
  let complete;
  let fail;
  const response = new Promise((resolve, reject) => {
    complete = resolve;
    fail = reject;
  });
  const timeout = setTimeout(() => fail(new Error(`${worker} timed out`)),
    15000);
  const context = vm.createContext({
    console, TextEncoder, TextDecoder, WebAssembly,
    Uint8Array, ArrayBuffer, DataView,
    crypto: globalThis.crypto,
    performance: globalThis.performance,
    setTimeout, clearTimeout,
    // Deliberately omit Node's process and fs globals.
    fetch: async () => new Response(wasm, {
      headers: {'Content-Type': 'application/wasm'},
    }),
    Event: class {
      constructor(type) { this.type = type; }
    },
    addEventListener(type, callback) { listeners.set(type, callback); },
    dispatchEvent(event) { listeners.get(event.type)?.(event); },
    postMessage(message) {
      if (message.type === 'error') fail(new Error(message.error));
      if (message.type === 'result') complete(message);
    },
    importScripts(...paths) {
      for (const path of paths) {
        const file = new URL(path.split('?')[0], assets);
        vm.runInContext(readFileSync(file, 'utf8'), context,
          {filename: file.pathname});
      }
    },
  });
  assert.equal(context.process, undefined);
  vm.runInContext(readFileSync(new URL(worker, assets), 'utf8'), context,
    {filename: worker});
  listeners.get('message')({data: {
    type: 'call', id: 1, source: 'json', filename: 'example.schema.json',
    operation: 'json-schema-to-ysd',
    input: JSON.stringify({
      type: 'object', properties: {name: {type: 'string'}},
    }),
  }});
  try {
    const result = await response;
    assert.equal(context.process.cwd(), '/');
    if (worker === 'schema-worker.js') {
      assert.equal(result.result.ok, true);
      assert.match(result.result.value, /\+Str/);
    } else {
      assert.equal(result.works, true);
      assert.equal(result.diff, '');
    }
    console.log(`${worker}: browser startup and queued request passed`);
  } finally {
    clearTimeout(timeout);
  }
}
process.exit(0);
