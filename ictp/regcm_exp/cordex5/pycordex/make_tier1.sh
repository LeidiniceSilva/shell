#!/bin/bash

#SBATCH --account CMPNS_ictpclim
#SBATCH -p dcgp_usr_prod
#SBATCH -N 1
#SBATCH --ntasks-per-node=112
#SBATCH -t 12:00:00
#SBATCH -J Pycordexer
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=mda_silv@ictp.it
#SBATCH --qos=qos_lowprio

datadir=$1
idate=$2

pycordex=/leonardo/home/userexternal/ggiulian/RegCM-CORDEX5/Tools/Scripts/pycordexer
mail=mda_silv@ictp.it
domain=CSAM-3
global=ERA5
experiment=evaluation
ensemble=r1i1p1f1
notes="None"
output="/leonardo_work/ICT26_ESP/CORDEX-CMIP6/DD/CORDEX-FPS_SESA"
proc=20
regcm_release=5.0
regcm_version_id=v1-r1
srfvars=ts,prhmax,prsn,tauu,tauv,zmla,prw,rsus,rlus,hfss,hfls
srfvars=$srfvars,ua50m,ua100m,ua150m,va50m,va100m,va150m,ta50m,hus50m
srfvars=$srfvars,mrros,mrro
radvars=clwvi,clivi,rlut,rsut,rsdt
stsvars=sfcWindmax,sundmean
atmvars=ua,va,ta,hus,zg,wa,mrsol,mrso,tsl

set -e
{
srffile=$datadir/*_SRF.${idate}*.nc
stsfile=$datadir/*_STS.${idate}*.nc
radfile=$datadir/*_RAD.${idate}*.nc
atmfile=$datadir/*_ATM.${idate}*.nc
$pycordex/pycordexer.py \
	-m $mail -d $domain -g $global -e $experiment -b $ensemble \
	-n "$notes" -o $output -p $proc -r $regcm_release \
	--regcm-version-id $regcm_version_id $srffile $srfvars
$pycordex/pycordexer.py \
	-m $mail -d $domain -g $global -e $experiment -b $ensemble \
	-n "$notes" -o $output -p $proc -r $regcm_release \
	--regcm-version-id $regcm_version_id $radfile $radvars
$pycordex/pycordexer.py \
	-m $mail -d $domain -g $global -e $experiment -b $ensemble \
	-n "$notes" -o $output -p $proc -r $regcm_release \
	--regcm-version-id $regcm_version_id $stsfile $stsvars
$pycordex/pycordexer.py \
	-m $mail -d $domain -g $global -e $experiment -b $ensemble \
	-n "$notes" -o $output -p $proc -r $regcm_release \
	--regcm-version-id $regcm_version_id $atmfile $atmvars
}

#dirnow=$PWD

#daydir=$output/CORDEX-CMIP6/DD/CSAM-3/ICTP/ERA5/evaluation/r0i0p0f0/RegCM5-0/v1-r1/day
#mondir=$output/CORDEX-CMIP6/DD/CSAM-3/ICTP/ERA5/evaluation/r0i0p0f0/RegCM5-0/v1-r1/mon

#mkdir -p $mondir && cd $mondir || exit 1
#for vars in "$daydir"/*; do
#  var=$(basename "$vars")
#  mkdir -p "$var"
#  cd "$var" || continue
#  python3 $pycordex/means.py "$daydir/$var"/* .
#  cd ../
#done

#cd $dirnow
