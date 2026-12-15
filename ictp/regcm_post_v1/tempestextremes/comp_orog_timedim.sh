#!/bin/bash

domain=AUS-12
dataset=ERA5

base=/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone
indir=$base/$domain/$dataset/input
outdir=$base/$domain/$dataset/input
orog=$base/orog/orog_${domain}_ERA5_evaluation_r1i1p1f1_ICTP_RegCM5-0_v1-r1_fx.nc

pre=${domain}_ERA5_evaluation_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr

for year in $(seq -w 1981 1981); do
    for month in $(seq -w 01 12); do

        psl=$indir/psl_${pre}_${year}${month}.nc
        out=$outdir/orog_${pre}_${year}${month}.nc

        if [ ! -f "$psl" ]; then
            echo "Missing: $psl"
            continue
        fi

        echo "Processing ${year}${month}"
        cdo -O chname,psl,orog -add -mulc,0 -selvar,psl $psl -selvar,orog $orog $out

    done
done
