#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 16
#SBATCH --ntasks-per-node=112
#SBATCH -t 12:00:00
#SBATCH -o logs/rcm_SLURM.out
#SBATCH -e logs/rcm_SLURM.err
#SBATCH -J CSAM-3
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

{
source /leonardo/home/userexternal/ggiulian/modules_new
set -eo pipefail

nl=$1
mpirun ./bin/regcmMPICLM45_cordex $nl
}
