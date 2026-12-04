#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 1
#SBATCH --ntasks-per-node=112
#SBATCH -t 12:00:00
#SBATCH -J Proc
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

CDO(){
    cdo -O -L -f nc4 -z zip "$@"
}

# Input 
input_dir="/leonardo/home/userexternal/mdasilva/leonardo_work/SAM-3km/postproc/cyclone/CFSv2"

# Process files 
for year in {2018..2021}; do

    for file in "$input_dir"/${year}/flxf${year}*.nc; do
    #for file in "$input_dir"/${year}/${year}*.nc; do
        echo "Processing $file..."

        # Skip if no files are found
        [ -e "$file" ] || continue

        filename=$(basename "$file")

        # Select var
        CDO selname,u10 "$file" "$input_dir/vars/u10_${filename%.nc}.nc"
        CDO selname,v10 "$file" "$input_dir/vars/v10_${filename%.nc}.nc"
        # CDO selname,msl "$file" "$input_dir/vars/msl_${filename%.nc}.nc"

    done
done

CDO mergetime "$input_dir/vars/u10_*.nc" "$input_dir/u10_CFSv2_6hr_2018-2021.nc"
CDO mergetime "$input_dir/vars/v10_*.nc" "$input_dir/v10_CFSv2_6hr_2018-2021.nc"

echo "Processing completed"
