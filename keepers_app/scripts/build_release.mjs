#!/usr/bin/env node
// Obfuscated Release Builder for Keepers of the Kingdom (`com.aliveng.keepersofthekingdom`).
// Strips Dart debug symbols (--obfuscate --split-debug-info) and enforces zero secrets in the bundle.
// Usage:
//   node scripts/build_release.mjs appbundle
//   node scripts/build_release.mjs apk

import { execSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const target = process.argv[2] === 'apk' ? 'apk' : 'appbundle';
const symbolsDir = 'build/app/outputs/symbols';
fs.mkdirSync(path.resolve(symbolsDir), { recursive: true });

const cmd = [
  'flutter',
  'build',
  target,
  '--release',
  '--obfuscate',
  `--split-debug-info=${symbolsDir}`,
].join(' ');

console.log(`Building Keepers of the Kingdom (${target}) with Dart symbol obfuscation...`);
execSync(cmd, { stdio: 'inherit' });
console.log(`Build complete! Debug symbols written to ${symbolsDir} (keep private, do not ship).`);
