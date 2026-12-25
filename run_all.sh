#!/bin/bash
R=~/Proj_simpleScalar; O=$R/results; mkdir -p $O/raw; S=$O/summary.txt; : > $S
chmod +x $R/pisa/sim-* $R/alpha/sim-*
g(){ grep -E "^$2[[:space:]]" "$1" | awk '{print $2}' | head -1; }
a(){ grep -E "^bpred_[a-z0-9]+\.bpred_addr_rate[[:space:]]" "$1" | awk '{print $2}' | head -1; }
p(){ printf "%-30s %s\n" "$1" "$2" | tee -a $S; }
cd $R/pisa
c(){ f=$O/raw/cache_${2//:/_}.txt; ./sim-cache -cache:dl1 dl1:$2 -redir:sim $f benchmarks/a.out >/dev/null 2>&1; p "$1 ($2)" "$(g $f dl1.miss_rate)"; }
echo "== EXP I: dl1 miss rate ==" | tee -a $S
for x in l f r; do c "DM policy $x" 1024:32:1:$x; done
for x in l f r; do c "4-way policy $x" 1024:32:4:$x; done
for s in 1024 256 128 64 32 16 8; do c "$s sets" $s:32:1:l; done
c "DM 32KB" 1024:32:1:l; c "2-way 32KB" 512:32:2:l; c "4-way 32KB" 256:32:4:l
cd $R/alpha
echo "== EXP II.1: sim-bpred addr rate ==" | tee -a $S
for b in taken nottaken bimod; do
 fl="-bpred $b"; [ $b = bimod ] && fl="$fl -bpred:bimod 2048"
 sb(){ f=$O/raw/bpred_${b}_$1.txt; shift; ./sim-bpred $fl -redir:sim $f "$@" >/dev/null 2>&1; }
 sb anagram benchmarks/anagram.alpha benchmarks/words < benchmarks/anagram.in
 sb go benchmarks/go.alpha 50 9 benchmarks/2stone9.in < /dev/null
 sb compress95 benchmarks/compress95.alpha < benchmarks/compress95.in
 sb cc1 benchmarks/cc1.alpha -O benchmarks/1stmt.i < /dev/null
 for n in anagram go compress95 cc1; do p "$b / $n" "$(a $O/raw/bpred_${b}_$n.txt)"; done
done
cd $R/pisa
echo "== EXP II.2: sim-outorder test-math ==" | tee -a $S
for cfg in taken nottaken bimod:2048 bimod:1024 bimod:512; do
 t=${cfg%%:*}; n=bpred_${cfg/:/}.cfg
 grep -v -E '^-bpred(:bimod)?[[:space:]]' config/default.cfg > config/$n
 echo "-bpred $t" >> config/$n
 [ $t = bimod ] && echo "-bpred:bimod ${cfg#*:}" >> config/$n
 f=$O/raw/outorder_${cfg/:/}.txt
 ./sim-outorder -config config/$n -redir:sim $f benchmarks/test-math >/dev/null 2>&1
 p "$cfg" "addr_rate=$(a $f)  IPC=$(g $f sim_IPC)"
done
echo "Done. Saved in $O/summary.txt"
