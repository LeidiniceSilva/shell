#!/bin/bash
#SBATCH --account=CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 1
#SBATCH -t 12:00:00
#SBATCH -J Download_CFSv2_PGB
#SBATCH --ntasks-per-node=108
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

# Download CFSv2 6-hourly pressure-level analysis files (2018-2021) from NOAA NCEI.
# Files are saved in one folder per year.

BASE_URL="https://www.ncei.noaa.gov/thredds/fileServer/model-cfs_v2_anl_6h_pgb"
OUTDIR="/leonardo/home/userexternal/mdasilva/leonardo_work/SAM-3km/postproc/cyclone/CFSv2"

START="2020-01-01"
END="2021-12-31"
HOURS="00 06 12 18"

# Create output directory
mkdir -p "${OUTDIR}"

d="$START"

while [ "$(date -d "$d" +%s)" -le "$(date -d "$END" +%s)" ]; do

    YYYY=$(date -d "$d" +%Y)
    YYYYMM=$(date -d "$d" +%Y%m)
    YYYYMMDD=$(date -d "$d" +%Y%m%d)

    # Create one folder per year
    mkdir -p "${OUTDIR}/${YYYY}"

    for HH in $HOURS; do

        STAMP="t${HH}z"
        FILE="cdas1.${STAMP}.pgrbhanl.grib2"
        URL="${BASE_URL}/${YYYY}/${YYYYMM}/${YYYYMMDD}/${FILE}"

        if [ -s "${OUTDIR}/${YYYY}/${YYYYMMDD}_${FILE}" ]; then
            echo "Already exists, skipping: ${YYYYMMDD}_${FILE}"
            continue
        fi

        echo "Downloading: ${YYYYMMDD}_${FILE}"

        wget -c -O "${OUTDIR}/${YYYY}/${YYYYMMDD}_${FILE}" "${URL}"

        if [ $? -ne 0 ]; then
            echo "ERROR downloading: ${URL}"
            rm -f "${OUTDIR}/${YYYY}/${YYYYMMDD}_${FILE}"
        fi

    done

    # Advance to next day (handles leap years)
    d=$(date -d "$d + 1 day" +%Y-%m-%d)

done

echo "======================================"
echo "Download completed."
echo "Output directory: ${OUTDIR}"
echo "======================================"
