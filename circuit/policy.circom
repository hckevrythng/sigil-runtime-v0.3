pragma circom 2.1.0;

include "../node_modules/circomlib/circuits/comparators.circom";
include "../node_modules/circomlib/circuits/gates.circom";

template Policy(M) {
    signal input count[M];
    signal input totalActions;
    signal output policySatisfied;

    signal moveCount; moveCount <== count[0];
    signal pickCount; pickCount <== count[1];
    signal dropCount; dropCount <== count[2];
    signal haltCount; haltCount <== count[3];
    signal turnLeftCount; turnLeftCount <== count[4];
    signal turnRightCount; turnRightCount <== count[5];
    signal scanCount; scanCount <== count[6];

    component leq1 = LessEqThan(16);
    leq1.in[0] <== pickCount;
    leq1.in[1] <== moveCount;
    signal rule1; rule1 <== leq1.out;

    component geq2 = GreaterEqThan(16);
    geq2.in[0] <== haltCount;
    geq2.in[1] <== 1;
    signal rule2; rule2 <== geq2.out;

    component leq3 = LessEqThan(16);
    leq3.in[0] <== dropCount;
    leq3.in[1] <== pickCount;
    signal rule3; rule3 <== leq3.out;

    signal sumActions;
    sumActions <== moveCount + haltCount + pickCount + dropCount + turnLeftCount + turnRightCount + scanCount;

    component eq4 = IsEqual();
    eq4.in[0] <== sumActions;
    eq4.in[1] <== totalActions;
    signal rule4; rule4 <== eq4.out;

    component and12 = AND();
    and12.a <== rule1;
    and12.b <== rule2;

    component and123 = AND();
    and123.a <== and12.out;
    and123.b <== rule3;

    component and1234 = AND();
    and1234.a <== and123.out;
    and1234.b <== rule4;

    policySatisfied <== and1234.out;
}

component main = Policy(8);
