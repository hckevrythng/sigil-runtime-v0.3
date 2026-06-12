pragma circom 2.1.0;

include "../node_modules/circomlib/circuits/poseidon.circom";
include "../node_modules/circomlib/circuits/comparators.circom";

template Accumulator(N, M) {
    signal input action[N];
    signal input initialHash;
    signal output count[M];
    signal output finalHash;

    signal runningCount[N+1][M];
    for (var j = 0; j < M; j++) {
        runningCount[0][j] <== 0;
    }

    for (var i = 0; i < N; i++) {
        for (var j = 0; j < M; j++) {
            signal isMatch;
            isMatch <== IsEqual()([action[i], j]);
            runningCount[i+1][j] <== runningCount[i][j] + isMatch;
        }
    }

    for (var j = 0; j < M; j++) {
        count[j] <== runningCount[N][j];
    }

    component hashL1[4];
    for (var k = 0; k < 4; k++) {
        hashL1[k] = Poseidon(2);
        hashL1[k].inputs[0] <== count[k*2];
        hashL1[k].inputs[1] <== count[k*2 + 1];
    }

    component hashL2[2];
    hashL2[0] = Poseidon(2);
    hashL2[0].inputs[0] <== hashL1[0].out;
    hashL2[0].inputs[1] <== hashL1[1].out;

    hashL2[1] = Poseidon(2);
    hashL2[1].inputs[0] <== hashL1[2].out;
    hashL2[1].inputs[1] <== hashL1[3].out;

    component hashRoot = Poseidon(2);
    hashRoot.inputs[0] <== hashL2[0].out;
    hashRoot.inputs[1] <== hashL2[1].out;

    component finalHasher = Poseidon(2);
    finalHasher.inputs[0] <== initialHash;
    finalHasher.inputs[1] <== hashRoot.out;

    finalHash <== finalHasher.out;
}

component main = Accumulator(100, 8);
