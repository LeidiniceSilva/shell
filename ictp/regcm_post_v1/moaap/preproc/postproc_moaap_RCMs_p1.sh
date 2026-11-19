#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 16
#SBATCH --ntasks-per-node=112
#SBATCH -t 12:00:00
#SBATCH -J Proc
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

#__author__      = 'Leidinice Silva'
#__email__       = 'leidinicesilva@gmail.com'
#__date__        = 'Jan 20, 2026'
#__description__ = 'Posprocessing the RegCM with CDO'

{
set -eo pipefail

CDO(){
  cdo -O -L -f nc4 -z zip $@
}

INST=$1 # ICTP CNRM 
DOMAIN=$2 # EUR-12
DATASET=$3 # ERA5
EXP=$4 # evaluation
YR_I=$5 # 2000 1995
YR_F=$6 # 2009 2014

echo "INST=${INST}, DOMAIN=${DOMAIN}, DATASET=${DATASET}, EXP=${EXP}, YR_I=${YR_I}, YR_F=${YR_F}"

if [ "${DATASET}" == "ERA5" ]; then
    DATASET_="ERA5"
elif [ "${DATASET}" == "CNRM-ESM2-1" ]; then
    DATASET_="CNRM-ESM2-1"
else
    DATASET_="ECEarth"
fi

if [ ${DOMAIN} = 'SAM-12'  ]; then 
	DIR_I="/leonardo_work/ICT26_ESP/CORDEX-CMIP6/DD/${DOMAIN}/ICTP/${DATASET}/${EXP}/r1i1p1f1/RegCM5-0/v1-r1/1hr/pr/v20260622"
elif [ ${DOMAIN} = 'EUR-12'  ]; then
	#DIR_I="/leonardo_work/ICT26_ESP/CORDEX-CMIP6/DD/${DOMAIN}/ICTP/${DATASET}/${EXP}/r1i1p1f1/RegCM5-0/v1-r1/1hr/pr/v20260622"
	#DIR_I="/leonardo/home/userexternal/mdasilva/leonardo_work/MOAAP/paper/dataset/RCMs/CNRM/EUR-12/evaluation/ERA5/EUR-12"
        DIR_I="/leonardo/home/userexternal/mdasilva/leonardo_work/MOAAP/paper/dataset/RCMs/CNRM/EUR-12/historical/CNRM-ESM2-1"
else
	echo "Error: Unknown DOMAIN = ${DOMAIN}"
	exit 1
fi	

echo
echo "--------------- INIT POSPROCESSING MODEL ----------------"

# Part I
DIR_II="/leonardo/home/userexternal/mdasilva/leonardo_work/MOAAP/paper/dataset/RCMs/${INST}/${DOMAIN}/${EXP}/${DATASET}/preproc"

# Loop year by year 
for FILE in "${DIR_I}"/pr_*.nc; do
    [ -f "${FILE}" ] || continue

    BASENAME=$(basename "${FILE}")
    YEAR=$(echo "${BASENAME}" | sed -E 's/.*_1hr_([0-9]{4})[0-9]{8}-.*/\1/')
    if [ "${YEAR}" -ge ${YR_I} ] && [ "${YEAR}" -le ${YR_F} ]; then
        CDO mulc,3600 "${FILE}" "${DIR_II}/${BASENAME}"
    fi

done

}
