// test_googlechart_drawn.js -- helper for test_googlechart_filters.do.
//
// Runs the engine inside a googlechart HTML page under Node.js, with small
// stand-ins for the browser and google.visualization, and writes what the
// renderer would hand to chart.draw() as one line of JSON:
//   { "title":..., "cols":[...], "rows":[...], "colors":[...], "series":{...}, "dates":[...],
//     "export_cols":[...], "export_rows":[...] }
// No network: the Google Charts loader is never fetched.
//
// Usage: node test_googlechart_drawn.js page.html out.json
"use strict";
const fs = require("fs"), vm = require("vm");
const html = fs.readFileSync(process.argv[2], "utf8");
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);

function el() {
  const e = { style: {}, dataset: {}, children: [], innerHTML: "", textContent: "",
    classList: { add() {}, remove() {}, toggle() {}, contains() { return false; } },
    appendChild(c) { this.children.push(c); return c; }, insertBefore(c) { return c; },
    addEventListener() {}, setAttribute() {}, removeChild() {}, remove() {},
    querySelector() { return el(); }, querySelectorAll() { return []; },
    getBoundingClientRect() { return { top: 0, bottom: 100 }; } };
  e.parentNode = { insertBefore(c) { return c; }, appendChild(c) { return c; } };
  return e;
}
const byId = {};
const document = { body: el(), getElementById(id) { return byId[id] || (byId[id] = el()); },
  createElement() { return el(); }, createTextNode() { return el(); },
  querySelector() { return el(); }, querySelectorAll() { return []; }, addEventListener() {} };

function DataTable() { this.cols = []; this.rows = []; }
DataTable.prototype = {
  addColumn(t, l) { this.cols.push(typeof t === "object" ? t : { type: t, label: l }); },
  addRow(r) { this.rows.push(r); }, addRows(rs) { rs.forEach(r => this.rows.push(r)); },
  getNumberOfColumns() { return this.cols.length; }, getNumberOfRows() { return this.rows.length; },
  getColumnLabel(i) { return this.cols[i].label; }, getColumnType(i) { return this.cols[i].type; },
  getValue(r, c) { return this.rows[r][c]; }, getFormattedValue(r, c) { return String(this.rows[r][c]); },
  setCell() {}, setProperty() {}, setFormattedValue() {} };
function Chart() { this.draw = function () {}; this.clearChart = function () {}; this.getImageURI = function () { return ""; }; }
const viz = new Proxy({
  DataTable, events: { addListener() {} }, arrayToDataTable() { return new DataTable(); },
  DataView: function (dt) { this.setColumns = function () {}; this.toDataTable = function () { return dt; }; },
  ChartWrapper: function () { this.draw = function () {}; },
  ControlWrapper: function () { this.getState = () => ({ lowValue: 0 }); this.setState = () => {}; this.draw = () => {}; },
  Dashboard: function () { this.bind = () => {}; this.draw = () => {}; },
  NumberFormat: function () { this.format = () => {}; }
}, { get(t, k) { return k in t ? t[k] : Chart; } });

const ctx = { document, console, navigator: {}, setTimeout() { return 0; }, setInterval() { return 0; },
  clearInterval() {}, addEventListener() {}, requestAnimationFrame() {}, getComputedStyle() { return {}; },
  Blob: function () {}, URL: { createObjectURL() { return ""; } },
  google: { charts: { load() {}, setOnLoadCallback(f) { f(); } }, visualization: viz } };
ctx.window = ctx;
vm.createContext(ctx);
scripts.forEach(s => vm.runInContext(s, ctx));

const c = ctx.__GOOGLECHART_STATE__.ctx;
const D = vm.runInContext("Date", ctx), two = n => String(n).padStart(2, "0");
// Date cells as the reader sees them: the day in the reader's own time zone.
const dates = c.dataTable.rows.map(r => r.filter(v => v instanceof D)
  .map(d => d.getFullYear() + "-" + two(d.getMonth() + 1) + "-" + two(d.getDate()) + " " + two(d.getHours()) + ":" + two(d.getMinutes())));
const ex = c.exportTable ? c.exportTable() : c.dataTable;
fs.writeFileSync(process.argv[3], JSON.stringify({
  title: c.opts.title, cols: c.dataTable.cols.map(x => x.label), rows: c.dataTable.rows,
  colors: c.opts.colors, series: c.opts.series, dates: dates,
  export_cols: ex.cols.map(x => x.label), export_rows: ex.rows }) + "\n");
