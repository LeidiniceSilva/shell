#!/bin/bash

domain=SAM-12
dataset=ERA5
type=evaluation

dir=/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone/${domain}/${dataset}/

for year in $(seq -w 1981 1981); do
    for month in $(seq -w 01 12); do

# input
inFile_psl=${dir}input/psl_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc
inFile_uas=${dir}input/uas_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc
inFile_vas=${dir}input/vas_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc
inFile_zg300=${dir}input/zg300_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc
inFile_zg500=${dir}input/zg500_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc
inFile_orog=${dir}input/orog_${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr_${year}${month}.nc

# output

Detect=${dir}output/Detect_${dataset}_${type}_${year}${month}.dat
Stitch=${dir}output/Stitch_${dataset}_${type}_${year}${month}.dat

/leonardo/home/userexternal/mdasilva/tempestextremes/bin/DetectNodes \
--in_data "$inFile_psl;$inFile_uas;$inFile_vas;$inFile_zg300;$inFile_zg500;$inFile_orog" \
--out "$Detect" \
--searchbymin psl \
--closedcontourcmd "psl,200.0,5.5,0;_DIFF(zg300,zg500),-58.8,6.5,1.0" \
--latname "lat" --lonname "lon" \
--mergedist 6.0 \
--regional \
--outputcmd "psl,min,0;_VECMAG(uas,vas),max,2;orog,min,0"

/leonardo/home/userexternal/mdasilva/tempestextremes/bin/StitchNodes \
--in "$Detect" --out "$Stitch" \
--in_fmt "lon,lat,slp,wind,z" \
--mintime "54h" --maxgap "24h" --range 6.0 \
--threshold "wind,>=,10.0,10;lon,<=,180.0,10;lon,>=,100.0,10;lat,<=,50.0,10;lat,>=,0.0,10;z,<=,150.0,10"

    done
done

exit
