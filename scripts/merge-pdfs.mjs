#!/usr/bin/env node
/**
 * Merges multiple single-page PDFs into one multi-page PDF.
 *
 * Usage:
 *   node scripts/merge-pdfs.mjs [--delete] <output.pdf> <input1.pdf> [input2.pdf ...]
 *
 * --delete  Remove the input files after a successful merge.
 *
 * Input files are merged in the order supplied. The agent should pass them
 * in step order so the final PDF reads chronologically.
 */

import { PDFDocument } from 'pdf-lib';
import { readFileSync, writeFileSync, unlinkSync, mkdirSync } from 'fs';
import { resolve, dirname } from 'path';

const args = process.argv.slice(2);
const deleteInputs = args.includes('--delete');
const rest = args.filter(a => a !== '--delete');

const [outputPath, ...inputPaths] = rest;

if (!outputPath || inputPaths.length === 0) {
  console.error('Usage: node scripts/merge-pdfs.mjs [--delete] <output.pdf> <input1.pdf> [input2.pdf ...]');
  process.exit(1);
}

const merged = await PDFDocument.create();

for (const inputPath of inputPaths) {
  const abs = resolve(inputPath);
  const bytes = readFileSync(abs);
  const doc = await PDFDocument.load(bytes);
  const indices = doc.getPageIndices();
  const pages = await merged.copyPages(doc, indices);
  pages.forEach(p => merged.addPage(p));
}

const absOutput = resolve(outputPath);
mkdirSync(dirname(absOutput), { recursive: true });
writeFileSync(absOutput, await merged.save());
console.log(`Merged ${inputPaths.length} page(s) → ${outputPath}`);

if (deleteInputs) {
  for (const inputPath of inputPaths) {
    unlinkSync(resolve(inputPath));
  }
  console.log(`Deleted ${inputPaths.length} source file(s).`);
}
