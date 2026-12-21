# Research data for resilience studies of freshwater communities in Sweden

The data folder contains raw, processed and derived datasets used in the research, including freshwater invertebrate community data, lake characteristics, taxonomic information and environmental variables. The included datasets are made available for research purposes. Information on the original data providers, applicable licenses and recommended citations is provided separately for each dataset below.

## Data Availability

The data and R code required to reproduce the analyses are available from Zenodo. To reproduce the analyses, download the data folder and place it in the root directory of the associated R project (linked from the Zenodo data record). The datasets are provided for research purposes. Original data providers, applicable licenses and recommended citations are specified separately for each dataset below.

**Zenodo data doi**: 10.5281/zenodo.25498376

## Description of Datasets

-   **`data/raw/data.rda`**
    -   **Description**: Previously processed version of the invertebrate dataset, derived from national environmental monitoring data provided by the Swedish University of Agricultural Sciences (SLU). The dataset originates from the raw data files `Inverts5reps1.xlsx` and `Inverts5reps2.xlsx`. This version is outdated and is included as an archived data source because it contains information used in the research.
    -   **Source data:** Swedish University of Agricultural Sciences (SLU). (2024). National environmental monitoring data. The monitoring programme is commissioned by the Swedish Agency for Marine and Water Management (Havs- och vattenmyndigheten).
    -   **Acknowledgement**: The original data were provided by SLU, which serves as both data host and implementing organisation for the national environmental monitoring programme. The programme is commissioned by the Swedish Agency for Marine and Water Management (Havs- och vattenmyndigheten).
    -   **License**: CC0 1.0 Universal (Public Domain Dedication). <https://creativecommons.org/publicdomain/zero/1.0/>
    -   **Citation:** See the citation for the compelte Zenodo dataset.
-   **`data/raw/Inverts5reps1.xlsx`** and **`Inverts5reps2.xlsx`**
    -   **Description**: Dataset obtained directly from the Swedish University of Agricultural Sciences (SLU), containing data from the national environmental monitoring programme.
    -   **Acknowledgement**: The data were provided by SLU, which serves as both data host and implementing organisation for the national environmental monitoring programme. The programme is commissioned by the Swedish Agency for Marine and Water Management (Havs- och vattenmyndigheten).
    -   **Data provider and implementing organisation**: Swedish University of Agricultural Sciences (SLU).
    -   **Commissioning organisation:** Swedish Agency for Marine and Water Management (Havs- och vattenmyndigheten).
    -   **License**: CC0 1.0 Universal (Public Domain Dedication). <https://creativecommons.org/publicdomain/zero/1.0/>
    -   **Citation**: Swedish University of Agricultural Sciences (SLU). (2024). National environmental monitoring data [Dataset]. Commissioned by the Swedish Agency for Marine and Water Management (Havs- och vattenmyndigheten). Included in [title of Zenodo deposit]. [https://doi.org/[Zenodo](https://doi.org/%5BZenodo?utm_source=chatgpt.com) DOI]
-   **`data/raw/``LakeInfo.csv`**
    -   **Description**: Information on lake metadata , including coordinates and lake area. Sourced from the Water Information System Sweden (VISS).
    -   **License**: CC0 1.0 Universal (Public Domain Dedication). <https://creativecommons.org/publicdomain/zero/1.0/>
    -   **Citation**: Länsstyrelsen. (2024). *Vatteninformationssytem Sverige (VISS): Data export* [Dataset]. <https://viss.lansstyrelsen.se/Exports.aspx>
-   **`data/raw/``TaxaNameChanges.xslx`**
    -   **Description:** List of historical and updated taxonomic names used by the data collectors, together with the corresponding taxon identifiers from the Swedish taxonomic database, Dyntaxa (Backlund, 2026). The list was provided by the authors of Fried-Petersen et al. (2020), who used parts of the same underlying dataset. Shared with permission from the authors.
    -   **License**: The data are licensed under the [Creative Commons Attribution 4.0 International License (CC-BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
    -   **Citation**: Fried-Petersen et al. (2020). Taxonomic name correspondence list for Swedish lake benthic invertebrates [Data file]. Included in [title of Zenodo deposit], [https://doi.org/[Zenodo](https://doi.org/[Zenodo) DOI].
-   **`data/raw/``tot_P/slu_mvm_*`**
    -   **Description**: Lake total phosphorus (TP) data retrieved from the Miljödata-MVM database, hosted by the Swedish University of Agricultural Sciences (SLU). The datasets in the `tot_P` folder contains measurements of total phosphorus concentrations in Swedish lakes and was used to characterise lake nutrient status, along with metadata.
    -   **License**: CC0 1.0 Universal (Public Domain Dedication). <https://creativecommons.org/publicdomain/zero/1.0/>
    -   **Citation**: Swedish University of Agricultural Sciences (SLU) (2026). *Miljödata MVM* (Database version 2026:2.23.00). Retrieved 2026, April 29, from <https://miljodata.slu.se/MVM/>

## License & Citation

-   **Code:** The R scripts and associated code in this repository are licensed under the [MIT License](LICENSE).
-   **Data:** The datasets included in this repository are subject to the individual licenses specified in the dataset descriptions above.

## References

-   Backlund, M. (2026). Dyntaxa. Svensk taxonomisk databas (Dyntaxa. Swedish taxonomic database). SLU Artdatabanken (Swedish Species Information Centre). <https://doi.org/10.15468/j43wfc>

-   Fried-Petersen, H. B., Araya-Ajoy, Y. G., Futter, M. N., & Angeler, D. G. (2020). Drivers of long-term invertebrate community stability in changing Swedish lakes. Global Change Biology, 26(3), 1259–1270. <https://doi.org/10.1111/gcb.14952>
