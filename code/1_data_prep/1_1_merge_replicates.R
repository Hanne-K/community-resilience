######################################

# 1_1 Merge replicates

######################################

# We have two dataframes of raw data, spanning different time periods. 
# The dataframes are structured differently, and need to be cleaned separately
# before they can be merged.
# inverts1 has data from 1995 to 2012
# inverts2 has data from 2013 to 2021

# Should be saved as a df with the name "Replicate_Abun_Final_occurrence_df_v2"

# Check taxon names ------------------------------------------------------------

# Prep
# Read the table for taxonomy name changes
namech <- read_xlsx(here("data","raw","TaxaNameChanges.xlsx"), sheet = "in")

#  Load both occurrence files --------------------------------------------------

# Read the first file of replicate samples
inverts1 <- read_xlsx(here("data","raw","Inverts5reps1.xlsx"), sheet = "in")
# Read the second file of replicate samples
inverts2 <- read_xlsx(here("data","raw","Inverts5reps2.xlsx"), sheet = "in")

# Clean and reformat -----------------------------------------------------------

# Prepare both dfs for merge

## File 1 ----

### Fix column names and select data belonging to the monitoring ----

# Rename columns in the first dataset for consistency
inverts1 <- data.table::setnames(inverts1, old = names(inverts1), 
                     new = c('Lake','Sampling_point','Year','Month',
                             'Day','Min_depth','Max_depth','appf',
                             'Num_of_samp','Method','Level','Old_Name',
                             'dyntaxa_id','Rep_num','individualCount','Weight'))

# Filter the data for littoral zone and autumn samples
inverts1 <- filter(inverts1, Level == "L" & Month %in% c("9", "10", "11"))

### Add unique sampling event ID ----

# For inverts1, there is no unique parent event column. 
# We can make one, and call it the same as is used in inverts2. 
# The unique identifier in this dataset is the combination of Lake and date.
i1_check <- inverts1 %>% 
  dplyr::group_by(Lake,Year,Month) %>%
  dplyr::summarise(n_days = length(unique(Day)))

print(unique(i1_check$n_days))
# Obs, there are two instances where we have lakes with several sampling events 
# for the same year and month.

# Make id column
inverts1 <- inverts1 %>%
  dplyr::mutate(original_sample = paste(Lake,Year,Month,Day,
                                        sep = "_"))

### Add New_Name ----

# Taxa names: the df "inverts1" which has data from 1995 to 2012 uses the 
# so-called old names in the "namech" dataframe. And then, the df "inverts2" 
# uses the new names. We add the new names to inverts1, as part of the process 
# of creating a unified taxalist.

# The name change file is messy
# Start by removing all rows where there are NAs in New_Name
namech <- namech %>%
  dplyr::filter(!is.na(New_Name))
# go from 1343 obs to 1223
  
# Add updated taxa name, using the provided df "namech".
inverts1 <- dplyr::left_join(inverts1,namech[,c("Old_Name","New_Name")],
                             by = "Old_Name")
  
# Some of the names that are valid in old name, like Chironomidae, do not have 
# any corresponding new name. Therefore, the NAs now present in the New_Name 
# column will be filled with the info from the Old_Name.
inverts1 <- inverts1 %>%
  dplyr::mutate(New_Name = dplyr::case_when(
    is.na(New_Name) ~ Old_Name,
    TRUE ~ New_Name))

# Then, we can rename the column to Taxa_Name for consistency with df2
inverts1 <- inverts1 %>%
  dplyr::rename(Taxa_name = New_Name)

# Remove zero counts and rows where there is no info on individualcount
inverts1 <- inverts1 %>%
  dplyr::filter(individualCount > 0) 
# go from 172 954 obs to 169 255

## File 2 ----

### Fix date and select data belonging to the monitoring ----
# Separate sampled_date into Day, Month, and Year
# first remove ' UTC' at the end of each date
inverts2$sampled_date <- as.character(inverts2$sampled_date)
inverts2 <- separate(inverts2, sampled_date, c("Year", "Month", "Day"), sep = "-")

# Filter the second dataset for littoral zone and autumn samples
inverts2 <- filter(inverts2, X_Samplinglevels == "LITORAL" & Month %in% c("09", "10", "11"))

### Restructure from wide to long format ----

# Understanding the df structure
i2_check <- inverts2 %>%
  dplyr::group_by(order_number,name,analysis) %>%
  dplyr::summarise(nr_obs = n())

# There are in general five rows of information for every parent event 
# (unique ID found in column "original_sample"), and this info is marked with 
# analysis == BF_SP. Here we find info on all the unique taxa registered for 
# the parent event, and all averaged stats for these taxa for the parent event. 
# For instance, the Ind/Sample gives the average number of individuals for a 
# specific taxa, calculated by taking the mean number of counted individuals 
# across the five replicates taken at each parent event. Information on each 
# replicate is given in the rows where analysis == BF_QUANT. For each replicate,
# there are as many rows as there were taxa found in the corresponding parent 
# event. 

# Split the second dataset into taxa names and counts
# Record how many counts are in each of these
invertsmerge1 <- filter(inverts2, name == "Taxon name") # 36 759
invertsmerge2 <- filter(inverts2, name == "cntd individs") # 182 754
invertsmerge3 <- filter(inverts2, name == "TaxonDynTaxaName")
  # there are many counted zeroes in the counted individuals
  # and many where the entry only reads NULL

# Rename columns
# Taxa_name
invertsmerge1 <- invertsmerge1 %>%
  dplyr::rename(Taxa_name = entry)
# individualCount
invertsmerge2 <- invertsmerge2 %>%
  dplyr::rename(individualCount = entry)
# dyntaxa_id
invertsmerge3 <- invertsmerge3 %>%
  dplyr::rename(dyntaxa_id = entry)

# Add the taxon name and dyntaxa id to the df that holds info on all occurrences 
# across all replicates.

# Merge taxa names with counts
inverts2_final <- left_join(invertsmerge2,invertsmerge1[,c("original_sample","replicate_count","Taxa_name")], by = c("original_sample","replicate_count"))
# Merge dyntaxa_id with counts
inverts2_final <- left_join(inverts2_final,invertsmerge3[,c("original_sample","replicate_count","dyntaxa_id")], by = c("original_sample","replicate_count"))

### Tidy ----

# Make numeric, the NULL rows are turned to NAs
inverts2_final$individualCount <- as.numeric(inverts2_final$individualCount)
# Remove NAs
inverts2_final <- inverts2_final %>%
  dplyr::filter(!is.na(individualCount))

# Then, remove zero counts.These are just artifacts of the species x replicate 
# matrix, and not absence counts that will be used
inverts2_final <- inverts2_final %>%
  dplyr::filter(individualCount > 0)
  # Go from 182 754 observations to 97 114

# Remove rows where Taxa_name is NA. There are ca 10 rows originating from 
# inverts2. There are no info on the taxa name at all for these rows.
inverts2_final <- inverts2_final %>%
  dplyr::filter(!is.na(Taxa_name))
# There is one NULL
inverts2_final <- inverts2_final %>%
  dplyr::filter(!Taxa_name == "NULL")

# Rename for consistency
inverts2_final <- inverts2_final %>%
  dplyr::rename(Lake = description)

inverts2_final <- inverts2_final %>%
  dplyr::rename(Num_of_samp = x_num_sub_samples)

### Add replicate number ----

inverts2_final <- inverts2_final %>% 
  group_by(original_sample) %>% 
  mutate(Rep_num = dense_rank(sample_number)) %>% 
  ungroup()

# Merge File 1 and 2 -----------------------------------------------------------

# Merge, keeping relevant columns
Replicate_Abun_Final_v2 <- rbind(
  inverts1[,c("Lake","Year","Month","Day","original_sample","Num_of_samp","Rep_num","dyntaxa_id","Taxa_name","individualCount")],
  inverts2_final[,c("Lake","Year","Month","Day","original_sample","Num_of_samp","Rep_num","dyntaxa_id","Taxa_name","individualCount")]
)


# Clean lake names and add lakeID ----------------------------------------------

## Clean lake names ----

# There are some lakenames that were misspelled in the invertebrate data, 
# and some that have missing area.
# Östra Helgtjärn should be Östra Helgtjärnen
Replicate_Abun_Final_v2$Lake[Replicate_Abun_Final_v2$Lake == "Östra Helgtjärn"] <- "Östra Helgtjärnen"
# St. Lummersjön should be "Stora Lummersjön"
Replicate_Abun_Final_v2$Lake[Replicate_Abun_Final_v2$Lake == "St. Lummersjön"] <- "Stora Lummersjön"
# St Skärsjön should be Stora Skärsjön
Replicate_Abun_Final_v2$Lake[Replicate_Abun_Final_v2$Lake == "St Skärsjön"] <- "Stora Skärsjön"
# Fjätsjon Övre should be Övre Fjätsjön
Replicate_Abun_Final_v2$Lake[Replicate_Abun_Final_v2$Lake == "Fjätsjön Övre"] <- "Övre Fjätsjön"

# How many lake names?
length(unique(Replicate_Abun_Final_v2$Lake)) # 106

## Add lake ID number from the original df ----

# Load needed files: data version 1 (created by an earlier version of the analysis)
load(here("data","raw","data.rda"))

# Create simple lake df
lakenames_df <- data %>%
  dplyr::select(Lake,LakeID) %>%
  dplyr::distinct()

# Add LakeID
Replicate_Abun_Final_v2 <- dplyr::left_join(Replicate_Abun_Final_v2, lakenames_df, by = "Lake")

## Keep only 5-replicate events ----

# The sampling procedure is based on taking five replicate kick samples per parent sampling event. However, there are a few instances, in particular in the first years of sampling, where this protocol was not followed. We chose to remove all events where the standard protocol was not followed.

# Replicate check
print(unique(Replicate_Abun_Final_v2$Num_of_samp)) # 2,3,4 and 5 replicates

# Count how many
replicate_summary_df <- Replicate_Abun_Final_v2 %>%
  dplyr::select(original_sample,Num_of_samp) %>%
  dplyr::distinct()

replicate_summary_df <- replicate_summary_df %>%
  dplyr::group_by(Num_of_samp) %>%
  dplyr::summarise(n_original_samples = length(unique(original_sample)))

# 2492 sampling events follow the 5-replicate protocol. 
# 23 sampling events do not.

Replicate_Abun_Final_v2 <- Replicate_Abun_Final_v2 %>%
  dplyr::filter(!Num_of_samp < 5)
# Now reduced datapoints from 264526 to 266361.
# Reduced the total number of events from 2515 to 2492
# Removed less than 1 % of the events.

## Save Replicate_Abun_Final_v2 ----
save(Replicate_Abun_Final_v2, 
     file = here("data","processed","Replicate_Abun_Final_v2.rda"))
