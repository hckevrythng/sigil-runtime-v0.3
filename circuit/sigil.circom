pragma circom 2.1.0;

include "accumulator.circom";
include "policy.circom";

template Sigil(N, M) {
    signal input initialHash;
    signal input finalHash;
    signal input totalActions;
    signal input policySatisfied;
    signal input action[N];

    signal count[M];
    signal computedFinalHash;
    signal computedPolicySatisfied;

    component acc = Accumulator(N, M);
    acc.initialHash <== initialHash;
    for (var i = 0; i < N; i++) {
        acc.action[i] <== action[i];
    }

    computedFinalHash <== acc.finalHash;
    for (var j = 0; j < M; j++) {
        count[j] <== acc.count[j];
    }

    component pol = Policy(M);
    for (var j = 0; j < M; j++) {
        pol.count[j] <== count[j];
    }
    pol.totalActions <== totalActions;

    computedPolicySatisfied <== pol.policySatisfied;

    finalHash === computedFinalHash;
    policySatisfied === computedPolicySatisfied;
    policySatisfied === 1;
}

component main {public [initialHash, finalHash, totalActions, policySatisfied]} = Sigil(100, 8);
