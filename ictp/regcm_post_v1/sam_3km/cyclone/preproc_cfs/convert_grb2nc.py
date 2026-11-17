# -*- coding: utf-8 -*-

__author__      = "Leidinice Silva"
__email__       = "leidinicesilva@gmail.com"
__date__        = "Nov 13, 2026"
__description__ = "This script converts CFSv2 GRIB2 to NetCDF"

import os
import glob
import cfgrib
import xarray as xr

BASE_DIR = "/leonardo/home/userexternal/mdasilva/leonardo_work/SAM-3km/postproc/cyclone/CFSv2"
YEARS = [2018, 2019, 2020, 2021] # 2018, 2019, 2020, 2021
PATTERN = "flxf*.grb2"      # e.g. flxf2018090118.01.2018090118.grb2
OVERWRITE = False           # set True to redo files that already have a .nc

def convert_grib2_to_single_netcdf(grib_filename, output_netcdf):
    """
    Opens all messages from a multi-message GRIB2 file, merges them,
    and saves them into a single NetCDF4 file.
    """
    if not os.path.exists(grib_filename):
        print(f"Error: The file '{grib_filename}' was not found.")
        return False

    print(f"Processing GRIB2 file: {grib_filename}")

    try:
        # indexpath='' avoids writing .idx files next to the data
        datasets = cfgrib.open_datasets(grib_filename, backend_kwargs={"indexpath": ""})
        print(f"  Found {len(datasets)} distinct data groups. Merging...")

        master_ds = datasets[0]
        for i in range(1, len(datasets)):
            try:
                master_ds = xr.merge([master_ds, datasets[i]], compat="override")
            except Exception as merge_err:
                print(f"  Warning: Could not merge group {i} ({merge_err}). Skipping group.")

        print(f"  Saving: {output_netcdf}")
        master_ds.to_netcdf(output_netcdf, format="NETCDF4")

        master_ds.close()
        for ds in datasets:
            ds.close()

        print("  Done.")
        return True

    except Exception as e:
        print(f"  Error processing file: {e}")
        print("  Tip: Ensure your ecCodes library and cfgrib package are fully updated.")
        return False

def main():
    n_ok, n_fail, n_skip = 0, 0, 0

    for year in YEARS:
        year_dir = os.path.join(BASE_DIR, str(year))
        files = sorted(glob.glob(os.path.join(year_dir, PATTERN)))
        print(f"\n=== {year}: {len(files)} files in {year_dir} ===")

        for grib_file in files:
            # same folder, same name, .nc extension
            output_nc = os.path.splitext(grib_file)[0] + ".nc"

            if os.path.exists(output_nc) and not OVERWRITE:
                print(f"Skipping (already exists): {output_nc}")
                n_skip += 1
                continue

            if convert_grib2_to_single_netcdf(grib_file, output_nc):
                n_ok += 1
            else:
                n_fail += 1

    print(f"\nFinished. Converted: {n_ok} | Skipped: {n_skip} | Failed: {n_fail}")

if __name__ == "__main__":
    main()
