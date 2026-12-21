######################################

# 1_2 Add GBIF taxon info

######################################

# Df
load(file = here("data","processed","Replicate_Abun_Final_v2.rda"))

# Create taxalist from the merged raw data file --------------------------------

## Get original taxanames and rename species complexes ----

# Get unique taxanames as written in the raw data
taxalist_rawdata <- Replicate_Abun_Final_v2 %>%
  dplyr::select(Taxa_name,dyntaxa_id) %>%
  dplyr::distinct() %>%
  dplyr::arrange(Taxa_name)

# Inspect
print(unique(taxalist_rawdata$Taxa_name))

# Rename species complexes

# Make manual edits to taxanames where needed. Not in dyntaxa refers to that the 
# corresponding dyntaxa_id in the raw data is not found in dyntaxa.
taxalist_rawdata <- taxalist_rawdata %>%
  dplyr::mutate(name = case_when(
    Taxa_name == "Chaetopteryx-Annitella" ~ "Chaetopterygini", # tribus in dyntaxa
    Taxa_name == "Chironomus anthracinus-typ" ~ "Chironomus", # species complex
    Taxa_name == "Chironomus islandicus_C. hyperboreus" ~ "Chironomus", # not in dyntaxa
    Taxa_name == "Chironomus plumosus-typ" ~ "Chironomus", # species complex
    Taxa_name == "Chironomus salinarius-typ" ~ "Chironomus", # species complex
    Taxa_name == "Chironomus semireductus-typ" ~ "Chironomus", # species complex
    Taxa_name == "Cloeon simile gr." ~ "Cloeon", # species complex
    Taxa_name == "Cloeon dipterum gr." ~ "Cloeon dipterum",
    Taxa_name == "Cloeon dipterum_inscriptum" ~ "Cloeon", # species complex
    Taxa_name == "Coenagrion puella_C. pulchellum" ~ "Coenagrion", # species complex?
    Taxa_name == "Glossiphonia_Batracobdella" ~ "Glossiphoniidae", # species complex
    Taxa_name == "Micropsectra bidentata gr." ~ "Micropsectra bidentata", # not in dyntaxa (synonym)
    Taxa_name == "Microtendipes pedellus-typ" ~ "Microtendipes pedellus", # not found in dyntaxa
    Taxa_name == "Microtendipes rydalensis gr." ~ "Microtendipes rydalensis", # not in dyntaxa
    Taxa_name == "Mystacides longicornis_nigra" ~ "Mystacides", # species complex
    Taxa_name == "Oulimnius troglodytes-tuberculatus" ~ "Oulimnius", # aggregate (Oulimnius tuberculatus/troglodytes)
    Taxa_name == "Platycnemis pennipes_Pyrrhosoma nymphula" ~ "Zygoptera", # species complex
    Taxa_name == "Polypedilum breviantennatum gr." ~ "Polypedilum breviantennatum", # not in dyntaxa (is a synonym)
    Taxa_name == "Polypedilum laetum gr." ~ "Polypedilum laetum",
    Taxa_name == "Potthastia goedii gr." ~ "Potthastia gaedii", # not in dyntaxa
    Taxa_name == "Polypedilum nubeculosum gr." ~ "Polypedilum nubeculosum", # not in dyntaxa
    Taxa_name == "Psectrocladius septentrionalis-typ" ~ "Psectrocladius septentrionalis", # not in dyntaxa
    Taxa_name == "Psectrocladius sordidellus-typ" ~ "Psectrocladius sordidellus", # not in dyntaxa
    Taxa_name == "Radix balthica_labiata" ~ "Radix", # not in dyntaxa
    Taxa_name == "Sialis lutaria gr." ~ "Sialis",
    Taxa_name == "Thienemannimyia gr." ~ "Thienemannimyia", # not in dyntaxa
    TRUE ~ Taxa_name)
    )

# Remove dyntaxa id and create list of unique taxa names (there are cases of 
# several dyntaxa ids for the same taxa name, one correct one erraneous)
taxalist_rawdata <- taxalist_rawdata %>%
  dplyr::select(!dyntaxa_id) %>%
  dplyr::distinct()

## Add taxonomic info ----

# Add additional info for the taxa that could not be matched initially when 
# running the rgbif function.

# Higher taxonomy for names that GBIF does not match well on name alone.
# Names not in this table get NA in all five columns.
taxon_info <- tibble::tribble(
  ~name, ~phylum, ~class, ~order, ~family, ~genus,
  "Pentaneurini", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Rhyacophila", "Arthropoda", "Insecta", "Trichoptera", "Rhyacophilidae", "Rhyacophila",
  "Sphaerium", "Mollusca", "Bivalvia", "Sphaeriida", "Sphaeriidae", "Sphaerium",
  "Hydrachnidiae", "Arthropoda", "Arachnida", "Trombidiformes", "", NA,
  "Elodes", "Arthropoda", "Insecta", "Coleoptera", "Scirtidae", "Elodes",
  "Tanytarsini", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Capnia", "Arthropoda", "Insecta", "Plecoptera", "Capniidae", "Capnia",
  "Stagnicola", "Mollusca", "Gastropoda", NA, "Lymnaeidae", "Stagnicola",
  "Hirudinea", "Annelida", "Clitellata", NA, NA, NA,
  "Diptera", "Arthropoda", "Insecta", "Diptera", NA, NA,
  "Brachycera", "Arthropoda", "Insecta", "Diptera", NA, NA,
  "Chironomini", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Oligochaeta", "Annelida", "Clitellata", NA, NA, NA,
  "Radix", "Mollusca", "Gastropoda", NA, "Lymnaeidae", "Radix",
  "Diamesinae", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Chaetopterygini", "Arthropoda", "Insecta", "Trichoptera", "Limnephilidae", NA,
  "Tanypodinae", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Orthotrichia", "Arthropoda", "Insecta", "Trichoptera", "Hydroptilidae", "Orthotrichia",
  "Calopteryx", "Arthropoda", "Insecta", "Odonata", "Calopterygidae", "Calopteryx",
  "Orthocladiinae", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Ephemera", "Arthropoda", "Insecta", "Ephemeroptera", "Ephemeridae", "Ephemera",
  "Colymbetes", "Arthropoda", "Insecta", "Coleoptera", "Dytiscidae", "Colymbetes",
  "Colymbetinae", "Arthropoda", "Insecta", "Coleoptera", "Dytiscidae", NA,
  "Corixinae", "Arthropoda", "Insecta", "Hemiptera", "Corixidae", NA,
  "Dugesia", "Platyhelminthes", NA, "Tricladida", "Dugesiidae", "Dugesia",
  "Ephemerella", "Arthropoda", "Insecta", "Ephemeroptera", "Ephemerellidae", "Ephemerella",
  "Hydrophorus", "Arthropoda", "Insecta", "Diptera", "Dolichopodidae", "Hydrophorus",
  "Lepidostoma", "Arthropoda", "Insecta", "Trichoptera", "Lepidostomatidae", "Lepidostoma",
  "Pseudochironomini", "Arthropoda", "Insecta", "Diptera", "Chironomidae", NA,
  "Wiedemannia", "Arthropoda", "Insecta", "Diptera", "Empididae", "Wiedemannia",
  "Potamophylax", "Arthropoda", "Insecta", "Trichoptera", "Limnephilidae", "Potamophylax",
  "Tanypus", "Arthropoda", "Insecta", "Diptera", "Chironomidae", "Tanypus",
  "Gerris", "Arthropoda", "Insecta", "Hemiptera", "Gerridae", "Gerris",
  "Anodonta", "Mollusca", "Bivalvia", "Unionida", "Unionidae", "Anodonta",
  "Hydraena", "Arthropoda", "Insecta", "Coleoptera", "Hydraenidae", "Hydraena",
  "Sialis", "Arthropoda", "Insecta", "Megaloptera", "Sialidae", "Sialis",
  "Hydropsyche", "Arthropoda", "Insecta", "Trichoptera", "Hydropsychidae", "Hydropsyche",
  "Anisus", "Mollusca", "Gastropoda", NA, "Planorbidae", "Anisus",
  "Bagous", "Arthropoda", "Insecta", "Coleoptera", "Curculionidae", "Bagous",
  "Gammarus", "Arthropoda", "Malacostraca", "Amphipoda", "Gammaridae", "Gammarus",
  "Zygoptera", "Arthropoda", "Insecta", "Odonata", NA, NA,
  "Anisoptera", "Arthropoda", "Insecta", "Odonata", NA, NA
)

taxalist_rawdata <- dplyr::left_join(taxalist_rawdata, taxon_info, by = "name")


# Add GBIF backbone to taxalist ------------------------------------------------

## Match with GBIF backbone ----

# Prep the columns going into the rgbif function
taxalist_rawdata_for_GBIF <- taxalist_rawdata %>%
  dplyr::select(!Taxa_name) %>%
  dplyr::distinct() # for the GBIF taxalist, keep only distinct names

length(unique(taxalist_rawdata_for_GBIF$name)) # 633
  
# Run function
taxalist_GBIF <- rgbif::name_backbone_checklist(name_data = taxalist_rawdata_for_GBIF, strict = FALSE)
  # this function looks for column "name" as the name column

# We have some issues to fix initially
# Therefore, additional taxonomic info was added, to improve matching.

# How many matches before adding the extra info? 
match_df <- taxalist_GBIF %>%
  dplyr::group_by(matchType) %>%
  dplyr::summarise(n_matches = n())
  # Of 633 unique names, exact match for 575, 575/(575+1+27+30) = 91 %
  # After adding info manually, we have 600 exact, 30 higherrank and 3 fuzzy.
  # The higherrank are as expected - unrecognized levels are taken up to nearest recognized level
  # Fuzzy matches are as expected

taxalist_GBIF %>% filter(matchType =="NONE") # all fixed
taxalist_GBIF %>% filter(matchType =="HIGHERRANK") # 30, these are ok 
taxalist_GBIF %>% filter(matchType =="FUZZY") # 3, these are ok

# Do we have any duplicates?
length(unique(taxalist_GBIF$verbatim_name)) # 633, ok

## Add to taxalist ----

# The verbatim_name column (same as "name" column in the rawdata taxalist) is a 
# key that allows us to add the GBIF taxonomic backbone info to the main df

taxalist_rawdata <- dplyr::left_join(taxalist_rawdata[,c("Taxa_name","name")], 
                                     taxalist_GBIF[,c("usageKey","scientificName","rank","status",
                                                      "kingdom","phylum","order","family","genus",
                                                      "species","verbatim_name")],
                                     by = join_by(name == verbatim_name))

# The "Taxa_name" column holds the original writing of taxa names in the 
# replicate dataset. The correct name and taxa info for analysis can thereby be 
# added to the main dataset by using the column "Taxa_name" as a key

# Save
save(taxalist_rawdata, 
     file = here("data","processed","taxalist_rawdata.rda"))

# Add GBIF backbone to data ----------------------------------------------------

Replicate_Abun_Final_occurrence_df_v2 <- dplyr::left_join(Replicate_Abun_Final_v2,taxalist_rawdata,
                                                           by = "Taxa_name")
  # Could consider removing columns that might create confusion: Taxa_name and name

## Save Replicate_Abun_Final_occurrence_df_v2 ----
save(Replicate_Abun_Final_occurrence_df_v2, 
     file = here("data","processed","Replicate_Abun_Final_occurrence_df_v2.rda"))
