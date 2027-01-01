'use strict';
function predict(text, model=MODEL) {
  const words = text.normalize('NFC').toLowerCase().match(/\p{L}+/gu) || [];
  const active = new Map(), terms = new Map();
  for (const word of new Set(words)) {
    const keys = new Set(), padded = ' '+word+' ';
    for (let n=3; n<=5; n++) {
      for (let i=0; i+n<=padded.length; i++) {
        const key = padded.slice(i,i+n);
        if (Object.hasOwn(model.weights,key)) {
          keys.add(key);
          active.set(key,model.weights[key]);
        }
      }
    }
    const whole = ':'+word;
    if (model.wholeWords && Object.hasOwn(model.weights,whole)) {
      keys.add(whole);
      active.set(whole,model.weights[whole]);
    }
    terms.set(word,keys);
  }
  if (!active.size) return null;
  const rows = [...active.values()];
  const sum = (arr,fn) => arr.reduce((s,v)=>s+fn(v),0);
  const norm = Math.sqrt(sum(rows,w=>w[0]));
  const logits = model.bias.map((b,i)=>b+sum(rows,w=>w[i+1])/norm);
  const top = Math.max(...logits), best = logits.indexOf(top);
  const raw = logits.map(z=>Math.exp(z-top)), total = sum(raw,x=>x);
  const labels = model.metrics.labels;
  const scores = Object.fromEntries(labels.map((label,i)=>[label,raw[i]/total]));
  const clues = [...terms].map(([word,keys])=>[word,sum([...keys],k=>active.get(k)[best+1])])
    .filter(x=>x[1]>0).sort((a,b)=>b[1]-a[1]).slice(0,3).map(x=>x[0]);
  // Always flag near ties, even when the optional high-confidence filter is off.
  const sorted = Object.values(scores).sort((a,b) => b-a);
  const closeCall = sorted[0] - sorted[1] < 0.10;
  return {label:labels[best], scores, clues, closeCall, accepted:scores[labels[best]]>=model.selection.threshold};
}
