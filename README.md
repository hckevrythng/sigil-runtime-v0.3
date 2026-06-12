# Sigil Runtime v0.3

A verifiable policy compliance accumulator for AI agent action sequences.

Proves that an agent's actions satisfy declared policy thresholds without revealing the individual actions or their order. Verification takes ~3ms in a browser.

## What it does

An AI agent produces up to 100 actions. Those actions are categorized, counted, and committed via a Poseidon hash tree. A Groth16 zk-SNARK proves the count vector satisfies policy rules. A third party can verify compliance in a browser without seeing what the agent did.

## Policy rules

- Pick count must not exceed Move count
- At least one Halt required
- Drop count must not exceed Pick count
- All action counts must sum to total actions

## Stack

- Circom 2.1.0
- snarkjs 0.7.3
- Groth16 on BN254
- Poseidon hash (t=3)

## Structure

circuit/accumulator.circom — counts actions, builds hash tree
circuit/policy.circom — enforces policy rules
circuit/sigil.circom — composes accumulator and policy
circuit/witness_generator.js — generates witness from action list
verifier.html — browser-based proof verifier
build.sh — full build pipeline

## Usage

npm install
node circuit/witness_generator.js actions.json witness.json
bash build.sh

## Author

Cael Matris

## License

MIT
