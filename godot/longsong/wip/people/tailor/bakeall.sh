cd /tmp/claude-0/s/204396838936/scratchpad/tailor; export OPENBLAS_NUM_THREADS=1 NUMBA_NUM_THREADS=1
(nice -n 19 ../folkenv/bin/python bake.py robe m > out/bake3_robe_m.txt 2>&1; nice -n 19 ../folkenv/bin/python bake.py tunic f > out/bake3_tunic_f.txt 2>&1) &
(nice -n 19 ../folkenv/bin/python bake.py robe f > out/bake3_robe_f.txt 2>&1; nice -n 19 ../folkenv/bin/python bake.py tunic m > out/bake3_tunic_m.txt 2>&1) &
wait; echo done > out/bake3_done.txt
