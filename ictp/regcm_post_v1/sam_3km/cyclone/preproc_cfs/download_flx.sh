#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 1
#SBATCH -t 12:00:00
#SBATCH -J Download
#SBATCH --ntasks-per-node=108
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

#!/bin/bash
# Download CFSv2 6-hourly analysis flxf files (2018-2021) from NOAA NCEI
# Files are saved in one folder per year.

BASE_URL="https://www.ncei.noaa.gov/thredds/fileServer/model-cfs_v2_anl_6h_flxf"
OUTDIR="/leonardo/home/userexternal/mdasilva/leonardo_work/SAM-3km/postproc/cyclone/CFSv2"

START="2021-01-01"
END="2021-12-31"
HOURS="00 06 12 18"

d="$START"
while [ "$(date -d "$d" +%s)" -le "$(date -d "$END" +%s)" ]; do
    YYYY=$(date -d "$d" +%Y)
    YYYYMM=$(date -d "$d" +%Y%m)
    YYYYMMDD=$(date -d "$d" +%Y%m%d)

    mkdir -p "${OUTDIR}/${YYYY}"

    for HH in $HOURS; do
        STAMP="${YYYYMMDD}${HH}"
        FILE="flxf${STAMP}.01.${STAMP}.grb2"
        URL="${BASE_URL}/${YYYY}/${YYYYMM}/${YYYYMMDD}/${STAMP}/${FILE}"

        if [ -s "${OUTDIR}/${YYYY}/${FILE}" ]; then
            echo "Already exists, skipping: ${FILE}"
            continue
        fi

        echo "Downloading: ${FILE}"
        wget -P "${OUTDIR}/${YYYY}/" "${URL}" 

    done

    # date handles the calendar (including leap years like 2020-02-29)
    d=$(date -d "$d + 1 day" +%Y-%m-%d)
done

echo "Done."

