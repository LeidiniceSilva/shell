#!/bin/bash

domain=EUR-12
dataset=ERA5
exp=evaluation

year_i=1981
year_f=1981

dir=/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone/${domain}/${dataset}/
TE=/leonardo/home/userexternal/mdasilva/tempestextremes/bin
tag=${domain}_${dataset}_${exp}_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr

# avoid MPI errors 
export OMPI_MCA_pml=ob1
export OMPI_MCA_btl=self,vader

mkdir -p ${dir}output

# run per month
for ano in $(seq $year_i $year_f); do
for mes in 01 02 03 04 05 06 07 08 09 10 11 12; do
  period=${ano}${mes}               

  # input (all from the same month, including orog)
  inFile_slp=${dir}input/psl_${tag}_${period}.nc
  inFile_u10=${dir}input/uas_${tag}_${period}.nc
  inFile_v10=${dir}input/vas_${tag}_${period}.nc
  inFile_z3=${dir}input/zg300_${tag}_${period}.nc
  inFile_z5=${dir}input/zg500_${tag}_${period}.nc
  inFile_oro=${dir}input/orog_${tag}_${period}.nc

  # output
  Detect=${dir}output/Detect_${domain}_${dataset}_${exp}_${period}.dat
  Stitch=${dir}output/Stitch_${domain}_${dataset}_${exp}_${period}.dat

  echo "DetectNodes ${period}"
  ${TE}/DetectNodes \
  --in_data "$inFile_slp;$inFile_u10;$inFile_v10;$inFile_z3;$inFile_z5;$inFile_oro" \
  --out "$Detect" \
  --searchbymin psl \
  --closedcontourcmd "psl,200.0,5.5,0" \
  --thresholdcmd "orog,<=,1500.0,0" \
  --minabslat 20.0 \
  --latname "lat" --lonname "lon" \
  --regional \
  --mergedist 6.0 \
  --outputcmd "psl,min,0;_VECMAG(uas,vas),max,2;orog,min,0"

  echo "StitchNodes ${period}"
  ${TE}/StitchNodes \
  --in "$Detect" --out "$Stitch" \
  --in_fmt "lon,lat,slp,wind,z" \
  --mintime "24h" --maxgap "6h" --range 6.0 \
  --min_endpoint_dist 12.0

done
done
