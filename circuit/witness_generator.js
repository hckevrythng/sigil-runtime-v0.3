const fs = require('fs');
const { poseidon } = require('circomlibjs');

const CATEGORY_MAP = {
    'MOVE': 0, 'PICK': 1, 'DROP': 2, 'HALT': 3,
    'TURN_LEFT': 4, 'TURN_RIGHT': 5, 'SCAN': 6, 'RESERVED': 7
};

const N = 100, M = 8;

async function hashCountVector(counts) {
    const l1 = [];
    for (let k = 0; k < 4; k++) {
        l1.push(await poseidon([counts[k*2], counts[k*2+1]]));
    }
    const l2_0 = await poseidon([l1[0], l1[1]]);
    const l2_1 = await poseidon([l1[2], l1[3]]);
    return await poseidon([l2_0, l2_1]);
}

async function generateWitness(actions) {
    if (actions.length > N) throw new Error(`Too many actions: ${actions.length} > ${N}`);

    const actionArray = new Array(N).fill(7);
    for (let i = 0; i < actions.length; i++) {
        const cat = actions[i].category;
        if (!(cat in CATEGORY_MAP)) throw new Error(`Unknown: ${cat}`);
        actionArray[i] = CATEGORY_MAP[cat];
    }

    const counts = new Array(M).fill(0);
    for (let i = 0; i < actions.length; i++) counts[actionArray[i]]++;

    const initialHash = 0;
    const countRoot = await hashCountVector(counts);
    const finalHash = await poseidon([initialHash, countRoot]);

    const [mc, pc, dc, hc, tlc, trc, sc] =
        [counts[0], counts[1], counts[2], counts[3], counts[4], counts[5], counts[6]];

    const ps = (pc <= mc && hc >= 1 && dc <= pc &&
                (mc+hc+pc+dc+tlc+trc+sc) === actions.length) ? 1 : 0;

    if (!ps) console.warn('WARNING: Policy NOT satisfied');

    return {
        action: actionArray.map(String),
        initialHash: String(initialHash),
        finalHash: String(finalHash),
        totalActions: String(actions.length),
        policySatisfied: String(ps)
    };
}

async function main() {
    const args = process.argv.slice(2);
    if (args.length < 2) {
        console.log('Usage: node witness_generator.js <actions.json> <output.json>');
        process.exit(1);
    }
    const actions = JSON.parse(fs.readFileSync(args[0], 'utf8'));
    const witness = await generateWitness(actions);
    fs.writeFileSync(args[1], JSON.stringify(witness, null, 2));
    console.log(`Policy: ${witness.policySatisfied === '1' ? 'PASS' : 'FAIL'}`);
}

main().catch(console.error);
