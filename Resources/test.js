'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const context = vm.createContext({});
for (const filename of ['model.js', 'expanded.js', 'predict.js']) {
  const script = fs.readFileSync(path.join(__dirname, filename), 'utf8');
  vm.runInContext(script, context, { filename });
}
const { predict, metrics } = vm.runInContext('({ predict, metrics: MODEL.metrics })', context);
const categories = ['Ekonomi', 'Spor', 'Teknoloji'];
const sum = values => values.reduce((a, b) => a + b, 0);

function checkMetrics(metrics, categories) {
  const { labels, matrix, train, test: n, majority, accuracy, baseline } = metrics;
  assert.deepEqual([...labels].sort(), categories);
  assert.ok(Number.isInteger(train) && train > 0);
  assert.ok(Number.isInteger(n) && n > 0);
  assert.equal(matrix.length, labels.length);
  for (const row of matrix) {
    assert.equal(row.length, labels.length);
    assert.ok(row.every(v => Number.isInteger(v) && v >= 0));
    assert.ok(sum(row) > 0);
  }
  assert.equal(sum(matrix.map(sum)), n);
  const hits = sum(matrix.map((row, i) => row[i]));
  assert.ok(Math.abs(accuracy - hits / n) < 0.0001);
  assert.ok(labels.includes(majority));
  const baselineHits = sum(matrix[labels.indexOf(majority)]);
  assert.ok(Math.abs(baseline - baselineHits / n) < 0.0001);
  assert.ok(accuracy > baseline);
}

test('Test sonuçları hata matrisiyle tutarlı', () => checkMetrics(metrics, categories));

test('Boş veya sözcük içermeyen girişler sınıflandırılmıyor', () => {
  for (const input of ['', ' \t\n ', '…!? — 📰 🎾', 'qzxqzxqzx']) {
    assert.equal(predict(input), null, JSON.stringify(input));
  }
});

const examples = [
  ['Spor', 'Fußball: Bayern München gewinnt das Finale der Champions League'],
  ['Ekonomi', 'EZB senkt die Zinsen für Banken im Euroraum'],
  ['Teknoloji', 'Apple präsentiert neues iPhone mit schnellerem Prozessor'],
];

for (const [expected, title] of examples) {
  test(expected + ' — ' + title, () => {
    const result = predict(title);
    assert.ok(result);
    const { label, scores, clues } = result;
    assert.equal(label, expected);
    assert.deepEqual(Object.keys(scores).sort(), categories);
    const values = Object.values(scores);
    assert.ok(values.every(v => Number.isFinite(v) && v >= 0 && v <= 1));
    assert.ok(Math.abs(sum(values) - 1) < 1e-6);
    assert.equal(scores[label], Math.max(...values));
    assert.ok(Array.isArray(clues) && clues.every(word => typeof word === 'string'));
    assert.equal(predict(title.normalize('NFD')).label, expected);
  });
}

test('All 249 interface languages have complete string tables', () => {
  for (const filename of ['languages.js', 'locales.js']) {
    vm.runInContext(fs.readFileSync(path.join(__dirname, filename), 'utf8'), context);
  }
  const [names, translations] = vm.runInContext('[GOOGLE_LANGUAGES, LOCALES]', context);
  assert.equal(Object.keys(names).length, 249);
  for (const code of Object.keys(names)) {
    assert.equal(translations[code].length, 42, code);
    assert.ok(translations[code].every(s => typeof s === 'string' && s.trim()), code);
  }
});

const EXPANDED = vm.runInContext('EXPANDED', context);
const expandedExamples = {
  Sports: 'Bayern München gewinnt das Finale der Champions League',
  Economy: 'Europäische Zentralbank senkt die Zinsen für Banken',
  Technology: 'Apple präsentiert neues iPhone mit schnellerem Prozessor',
  Politics: 'SPÖ und ÖVP verhandeln über eine neue Koalition im Nationalrat',
  World: 'USA und Russland verhandeln über den Krieg in Syrien',
  Science: 'Forscher entdecken neue Galaxien im Universum',
  Culture: 'Filmfestival in Cannes eröffnet mit einem neuen Film',
  Society: 'Polizei ermittelt nach Verkehrsunfall in Wien',
  Nature: 'Klimawandel und Umweltverschmutzung bedrohen Tiere und Pflanzen',
};
const expandedLabels = Object.keys(expandedExamples).sort();

test('Expanded model metrics match the matrix and confidence filter', () => {
  checkMetrics(EXPANDED.metrics, expandedLabels);
  const { labels, threshold, test: selected, full_test: full } = EXPANDED.selection;
  assert.deepEqual(labels, EXPANDED.metrics.labels);
  assert.ok(threshold > 0 && threshold <= 1);
  assert.equal(full.accepted, EXPANDED.metrics.test);
  assert.equal(full.accuracy, EXPANDED.metrics.accuracy);
  for (const group of [selected, full]) {
    assert.equal(group.total, EXPANDED.metrics.test);
    assert.equal(group.correct + group.errors, group.accepted);
    assert.equal(group.accepted + group.rejected, group.total);
    assert.equal(group.coverage, group.accepted / group.total);
    assert.equal(group.accuracy, group.correct / group.accepted);
  }
});

for (const [expected, title] of Object.entries(expandedExamples)) {
  test('Expanded — ' + expected, () => {
    const { label, scores, accepted } = predict(title, EXPANDED);
    assert.equal(label, expected);
    assert.deepEqual(Object.keys(scores).sort(), expandedLabels);
    const values = Object.values(scores);
    assert.ok(values.every(v => Number.isFinite(v) && v >= 0 && v <= 1));
    assert.ok(Math.abs(sum(values) - 1) < 1e-12);
    assert.equal(scores[label], Math.max(...values));
    assert.equal(accepted, scores[label] >= EXPANDED.selection.threshold);
  });
}

test('Close scores require review independently of the confidence filter', () => {
  for (const [model, title] of [[EXPANDED,'Berlin'], [vm.runInContext('MODEL',context),'Medien']]) {
    const guess = predict(title, model);
    const [first, second] = Object.values(guess.scores).sort((a,b) => b-a);
    assert.ok(first-second < 0.1);
    assert.equal(guess.closeCall,true);
    assert.equal(guess.accepted,false);
  }
  assert.equal(predict(expandedExamples.Sports, EXPANDED).closeCall,false);
});

test('All interface choices include every action and keep substitution fields', () => {
  const values = vm.runInNewContext(
    fs.readFileSync(path.join(__dirname,'locales.js'),'utf8')+'\n;UI_TEXT'
  );
  const tokens = value => (value.match(/\{[a-z]+\}|%d/g)||[]).sort();
  assert.equal(Object.keys(values).length,249);
  const keys = Object.keys(values.en).sort();
  assert.equal(keys.length,80);
  for (const [code, table] of Object.entries(values)) {
    assert.deepEqual(Object.keys(table).sort(),keys,code);
    for (const key of keys) {
      assert.ok(table[key] && table[key].trim(),code+' '+key);
      assert.deepEqual(tokens(table[key]),tokens(key),code+' '+key);
    }
  }
  assert.equal(values.tr['Under development by {author}'],'{author} tarafından geliştirilmektedir');
});
