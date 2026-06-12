# Sigil Runtime v0.3 — Architecture Specification

## Honest Claim

Sigil Runtime v0.3 is a verifiable policy compliance accumulator for AI agent action sequences. It proves that an agent's actions, when categorized and counted, satisfy declared policy thresholds without revealing the individual actions or their order. Verification takes ~3ms in a browser.

This is NOT a general execution trace proof. The trace is flattened to a count vector before proving. Order and individual action payloads are lost. What is preserved: category counts and their satisfaction of policy constraints.

## System Components

Agent produces actions
Witness Gen runs on A17 or Browser
Prover uses snarkjs or server
Output is Proof (Groth16) plus Public Inputs
Verifier runs in Browser at 3ms

## Circuit Architecture

### 1. accumulator.circom
- Inputs: action[N] — array of field elements encoding action categories
- State: count[M] — M-dimensional count vector (one per action category)
- Logic: For each action, increment corresponding count. Chain Poseidon hashes.
- Output: finalHash — commitment to final count vector

### 2. policy.circom
- Inputs: count[M] — count vector from accumulator
- Logic: Threshold comparisons against policy constants
- Output: policySatisfied — boolean (1 if all rules pass, 0 otherwise)

### 3. sigil.circom (main)
- Composes accumulator + policy
- Exposes: finalHash, policySatisfied, publicCount[M] (optional)

## Trust Model

Property: Soundness — Relies on Groth16 plus trusted setup ceremony
Property: Zero-knowledge — Yes, action sequence hidden, only counts committed
Property: Trusted setup — Required, 2-party ceremony minimum
Property: Hardware — A17 for witness gen and proving (slow but works)

## Limitations

1. No execution trace: Order, timing, and action payloads are lost. Only category counts survive.
2. Fixed schema: Action categories and policy rules are hardcoded in the circuit. Changing them requires recompilation.
3. Proving latency: 30-120s per proof on A17 for N=100 actions, M=8 categories.
4. Trusted setup: If you forge the ceremony, you can forge proofs.
5. No recursion: Each session needs its own proof. No proof aggregation.

## Field and Hash

- Prime field: p = 21888242871839275222246405745257275088548364400416034343698204186575808495617 (BN254)
- Hash: Poseidon (t=3, alpha=5, 8 rounds) optimized for SNARKs
- Action encoding: 8-bit category ID plus 248-bit payload

## Version History

- v0.1: Lattice-based, abandoned, proving too expensive on A17
- v0.2: secp256k1 algebraic accumulator, runaway growth, unstable
- v0.3: Count vector plus Poseidon plus Groth16, this document

## Next Steps v0.4

- Policy DSL that compiles to Circom
- Recursive proof composition for session chaining
- Integration with actual agent framework
- Optional STARK fallback, no ceremony, larger proofs
