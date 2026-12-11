#!/usr/bin/zsh

cd /data/opensky/periodic/workdir/jsonl/callsigns/AFR/

for cs in $(cat all_cs_AFR.txt)
do
    printf "%-7s " $cs
    ~/devel/flights/analyse_callsign.sh $cs
done
