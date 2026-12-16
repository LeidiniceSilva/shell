#!/bin/bash

dir=/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone/SAM-12/ERA5/
TE=/leonardo/home/userexternal/mdasilva/tempestextremes/bin
tag=SAM-12_ERA5_evaluation_r1i1p1f1_ICTP_RegCM5-0_v1-r1_6hr

# avoid MPI errors on the login node (small tests only)
export OMPI_MCA_pml=ob1
export OMPI_MCA_btl=self,vader

mkdir -p ${dir}output

# ---------- one run per month: Detect + Stitch ----------
for pslFile in ${dir}input/psl_${tag}_*.nc; do
  period=$(basename $pslFile .nc)
  period=${period##*_}                      # e.g. 198101

  # input (all from the same month, including orog)
  inFile_slp=${dir}input/psl_${tag}_${period}.nc
  inFile_u10=${dir}input/uas_${tag}_${period}.nc
  inFile_v10=${dir}input/vas_${tag}_${period}.nc
  inFile_z3=${dir}input/zg300_${tag}_${period}.nc
  inFile_z5=${dir}input/zg500_${tag}_${period}.nc
  inFile_oro=${dir}input/orog_${tag}_${period}.nc

  # output
  Detect=${dir}output/Detect_SAM-12_${period}.dat
  Stitch=${dir}output/Stitch_SAM-12_${period}.dat

  echo "=== DetectNodes ${period} ==="
  ${TE}/DetectNodes \
  --in_data "$inFile_slp;$inFile_u10;$inFile_v10;$inFile_z3;$inFile_z5;$inFile_oro" \
  --out "$Detect" \
  --searchbymin psl \
  --closedcontourcmd "psl,200.0,5.5,0;_DIFF(zg300,zg500),-6.0,6.5,1.0" \
  --latname "lat" --lonname "lon" \
  --regional \
  --mergedist 6.0 \
  --outputcmd "psl,min,0;_VECMAG(uas,vas),max,2;orog,min,0"

  echo "=== StitchNodes ${period} ==="
  ${TE}/StitchNodes \
  --in "$Detect" --out "$Stitch" \
  --in_fmt "lon,lat,slp,wind,z" \
  --mintime "54h" --maxgap "24h" --range 8.0 \
  --threshold "wind,>=,10.0,10;z,<=,150.0,10"
done

