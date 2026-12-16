import cdsapi

dataset = "reanalysis-era5-single-levels"
client = cdsapi.Client()

output_dir = "/leonardo/home/userexternal/mdasilva/leonardo_work/TempestExtremes/ECyclone/ERA5/input"

variables = {
    "msl": "mean_sea_level_pressure",
    "u10": "10m_u_component_of_wind",
    "v10": "10m_v_component_of_wind"
}

for var_name, variable in variables.items():
    for year in ["1981", "1982"]:
        for month in [f"{m:02d}" for m in range(1, 13)]:

            request = {
                "product_type": ["reanalysis"],
                "variable": [variable],
                "year": [year],
                "month": [month],
                "day": [f"{d:02d}" for d in range(1, 32)],
                "time": ["00:00", "01:00", "02:00", "03:00", "04:00", "05:00", "06:00", "07:00", "08:00", "09:00", "10:00", "11:00", "12:00", "13:00", "14:00", "15:00", "16:00", "17:00", "18:00", "19:00", "20:00", "21:00", "22:00", "23:00"],
                "data_format": "netcdf",
                "download_format": "unarchived"
            }

            filename = f"{output_dir}/{var_name}_ERA5_6hr_{year}_{month}.nc"

            print(f"Downloading {filename}")
            client.retrieve(dataset, request).download(filename)
