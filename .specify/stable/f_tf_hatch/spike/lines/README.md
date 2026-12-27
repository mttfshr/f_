# Hatch Lines style spike (2026-12-27; "stripes")

The code behind the scratch patch Matt looked at. Not module code.

- `*.gen`: the stripe codeboxes (`blur_h`, `blur_v`, `axis`, `along`, `across`, `show`) and `src` (the turning still).
- `gen_patch.py`: writes `scratch/stripes_looks.maxpat` (`python3 gen_patch.py`).
- `bench_stripes.py`: compiles them on the GPU and runs the loop (`tests/bench.sh -q <this file>`).
- `offline_mock.py`: the first NumPy mock against hatch (`uv run --with numpy --with pillow python3 offline_mock.py`).
