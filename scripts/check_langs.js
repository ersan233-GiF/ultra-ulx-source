const fs = require('fs');
const path = require('path');
const langDir = 'lua/ulx/language';
const langs = ['zh-cn','en','lzh','ru'];
const data = {};

for (const lang of langs) {
    const content = fs.readFileSync(path.join(langDir, lang + '.lua'), 'utf8');
    const keys = new Set([...content.matchAll(/T\["(.+?)"]/g)].map(m => m[1]));
    data[lang] = keys;
    console.log(lang + ': ' + keys.size + ' entries');
}

const zh = data['zh-cn'];
console.log('');

for (const lang of ['en','lzh','ru']) {
    const missing = [...zh].filter(k => data[lang].has(k) === false);
    const extra = [...data[lang]].filter(k => zh.has(k) === false);
    if (missing.length > 0) {
        console.log(lang + ' MISSING ' + missing.length + ':');
        missing.slice(0, 30).forEach(k => console.log('  - ' + k));
    } else {
        console.log(lang + ': COMPLETE vs zh-cn');
    }
    if (extra.length > 0) {
        console.log(lang + ' EXTRA ' + extra.length + ':');
        extra.slice(0, 10).forEach(k => console.log('  - ' + k));
    }
}
