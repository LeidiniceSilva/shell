#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 1
#SBATCH -t 12:00:00
#SBATCH -J Postproc
#SBATCH --ntasks-per-node=108
#SBATCH --mail-type=FAIL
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

domain="EUR-12"
dataset="ERA5"
type="evaluation"
var_list="psl uas vas zg300 zg500"
path_out="/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone/${domain}/${dataset}/input"

for var in ${var_list}; do

    exp="${domain}_${dataset}_${type}_r1i1p1f1_ICTP_RegCM5-0_v1-r1"

    if [ ${var} == "psl" ] || [ ${var} == "uas" ] || [ ${var} == "vas" ]; then
        path="/leonardo_work/ICT26_ESP/CORDEX-CMIP6/DD/${domain}/ICTP/${dataset}/${type}/r1i1p1f1/RegCM5-0/v1-r1/1hr/${var}/v*"
    else
        path="/leonardo_work/ICT26_ESP/CORDEX-CMIP6/DD/${domain}/ICTP/${dataset}/${type}/r1i1p1f1/RegCM5-0/v1-r1/6hr/${var}/v*"
    fi

    for year in $(seq -w 1981 1981); do

        if [ ${var} == "psl" ] || [ ${var} == "uas" ] || [ ${var} == "vas" ]; then
            CDO selyear,${year} ${path}/${var}_${exp}_1hr_${year}*.nc ${path_out}/${var}_${exp}_1hr_${year}.nc
            CDO selhour,00,06,12,18 ${path_out}/${var}_${exp}_1hr_${year}.nc ${path_out}/${var}_${exp}_6hr_${year}.nc
            rm ${path_out}/${var}_${exp}_1hr_${year}.nc
        else
            CDO selyear,${year} ${path}/${var}_${exp}_6hr_${year}*.nc ${path_out}/${var}_${exp}_6hr_${year}.nc
        fi

        for month in $(seq -w 01 12); do
            CDO selmon,${month} ${path_out}/${var}_${exp}_6hr_${year}.nc ${path_out}/${var}_${exp}_6hr_${year}${month}.nc
        done

        rm ${path_out}/${var}_${exp}_6hr_${year}.nc

    done

done

}
