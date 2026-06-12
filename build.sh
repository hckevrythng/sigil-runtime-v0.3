#!/bin/bash
# build.sh — Sigil Runtime v0.3 Build Pipeline

set -e

CIRCUIT="sigil"
PTAU="powersOfTau28_hez_final_14.ptau"

compile() {
    echo "[1/4] Compiling circuit..."
    circom ${CIRCUIT}.circom --r1cs --wasm --sym -o .
    echo "✓ Compilation complete"
    echo "  DOWNLOAD TO A17: ${CIRCUIT}.wasm, ${CIRCUIT}.r1cs"
}

setup() {
    echo "[2/4] Trusted Setup Ceremony"
    echo "  ⚠️  IMPORTANT: Use 2+ parties for production!"
    
    if [ ! -f "$PTAU" ]; then
        wget https://hermez.s3-eu-west-1.amazonaws.com/$PTAU
    fi
    
    snarkjs powersoftau new bn128 14 pot14_0000.ptau -v
    snarkjs powersoftau contribute pot14_0000.ptau pot14_0001.ptau --name="Party 1" -v -e="random_entropy"
    snarkjs powersoftau prepare phase2 pot14_0001.ptau pot14_final.ptau -v
    snarkjs groth16 setup ${CIRCUIT}.r1cs pot14_final.ptau ${CIRCUIT}_0000.zkey
    
    # INSECURE DEMO: single party
    cp ${CIRCUIT}_0000.zkey ${CIRCUIT}_final.zkey
    snarkjs zkey export verificationkey ${CIRCUIT}_final.zkey verification_key.json
    echo "✓ Setup complete (INSECURE — single party)"
}

prove() {
    echo "[3/4] Generating Proof"
    node ${CIRCUIT}_js/generate_witness.js ${CIRCUIT}_js/${CIRCUIT}.wasm witness.json witness.wtns
    snarkjs groth16 prove ${CIRCUIT}_final.zkey witness.wtns proof.json public.json
    echo "✓ Proof generated"
}

verify() {
    echo "[4/4] Verifying Proof"
    snarkjs groth16 verify verification_key.json public.json proof.json
    echo "✓ Verification complete"
}

case "${1:-full}" in
    compile) compile ;;
    setup) setup ;;
    prove) prove ;;
    verify) verify ;;
    full) compile && setup && prove && verify ;;
    *) echo "Usage: $0 {compile|setup|prove|verify|full}"; exit 1 ;;
esac

