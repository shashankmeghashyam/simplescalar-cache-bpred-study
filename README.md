# Cache & Branch Prediction Study in SimpleScalar

Course project for **EECE 7352 Computer Architecture**, Northeastern University (Fall 2026).

This project measures how L1 data cache organization and branch prediction strategy affect processor performance, using the SimpleScalar toolset on PISA and Alpha benchmarks. All 33 simulations are run by a single Bash script, and every simulator output is saved for reproducibility.

## Key results

| Finding | Result |
|---|---|
| L1 D-cache miss rate vs. size | Stays under 0.057 down to 64 sets (2 KB), then rises 5× to 0.194 at 8 sets |
| Replacement policy (4-way) | Random 0.0329 vs. LRU/FIFO 0.0342; identical (0.0391) when direct-mapped |
| Associativity at 32 KB | Direct-mapped 0.0391 → 2-way 0.0380; no further gain at 4-way |
| Bimodal vs. static prediction (test-math) | Address prediction rate 0.33 → 0.88 |
| IPC impact (sim-outorder) | IPC 0.640 → 0.936 (+46%) with bimod 2048 |
| Bimodal across Alpha SPEC benchmarks | 0.78–0.96 (gcc, go, compress, anagram) |

## Experiments

### Experiment I: Cache (sim-cache, PISA, benchmark `a.out`)

Only the L1 data cache was varied; all other caches kept their defaults. Default: `-cache:dl1 dl1:1024:32:1:l` (1024 sets, 32-byte blocks, direct-mapped, LRU).

1. **Replacement policy:** LRU, FIFO and Random, at direct-mapped and 4-way.
2. **Number of sets:** 1024, 256, 128, 64, 32, 16, 8 (direct-mapped).
3. **Associativity at constant 32 KB size:** direct-mapped (1024 sets), 2-way (512 sets), 4-way (256 sets).

### Experiment II: Branch prediction

1. **sim-bpred (Alpha):** taken, not-taken and bimodal (2048 entries) on `cc1`, `go`, `compress95` and `anagram`.
2. **sim-outorder (PISA, benchmark `test-math`):** taken, not-taken, and bimodal with 2048, 1024 and 512 entries. Each case uses a copy of `config/default.cfg` with only the `-bpred` and `-bpred:bimod` lines changed.

## Repository layout

```
run_all.sh          Runs every experiment and writes results/
config/             sim-outorder configuration files, one per predictor
results/summary.txt Summary of all results
results/raw/        Full output of every simulator run
report/             Project report (PDF), including terminal output from my runs
```

## How to reproduce

1. Get the SimpleScalar 3.0 simulators and benchmarks for PISA and Alpha (from the course materials or the SimpleScalar distribution). They are **not** included here because SimpleScalar's license does not allow redistribution.
2. Place them in a `Proj_simpleScalar/` folder with `pisa/` and `alpha/` subfolders.
3. Copy `run_all.sh` and `config/` into that folder and run:

```bash
bash run_all.sh
```

Results are written to `results/summary.txt`, and every raw simulator output goes to `results/raw/`.

**Environment:** Ubuntu on WSL 2 (Windows 11).

## Takeaways

- Miss rate is driven mostly by cache size: it stays low until the cache no longer holds the program's working set, then climbs sharply.
- Associativity removes conflict misses, with little extra benefit beyond 2-way for this workload.
- Replacement policy only matters once the cache is set-associative.
- A bimodal predictor is consistently more accurate than static prediction, and that accuracy translates directly into higher IPC.

## Author

Shashank Meghashyam · M.S. Electrical and Computer Engineering, Northeastern University
