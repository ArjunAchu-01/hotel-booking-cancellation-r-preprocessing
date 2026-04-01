rm(list = ls())
cat("\014")

getwd()
list.files()

if (!dir.exists("outputs")) dir.create("outputs")
if (!dir.exists("outputs/plots")) dir.create("outputs/plots")

#install packages
if(!require(dplyr)) install.packages('dplyr')
if(!require(ggplot2)) install.packages('ggplot2')
if(!require(readr)) install.packages('readr')

#load the packages
library(dplyr)
library(ggplot2)
library(readr)


#Load packages
hotel_r <- read_csv('hotel_bookings.csv', show_col_types = FALSE)
head(hotel_r)
dim(hotel_r)

str(hotel_r)
summary(hotel_r)

sink('outputs/structure_summary.txt')
cat('STRUCTURE\n')
str(hotel_r)
cat('\n\nSUMMARY\n')
print(summary(hotel_r))
sink()

#missingness
na_count <- apply(is.na(hotel_r),2, sum)
na_perc <- na_count/nrow(hotel_r)*100

missing_table <- data.frame(
  feature = names(na_count),
  na_count= as.integer(na_count),
  na_perc= round(as.numeric(na_perc),4)
)

missing_table <- missing_table[order(-missing_table$na_perc), ]

missing_table
write.csv(missing_table,'outputs/1missing.csv',row.names=FALSE)

hotel <- hotel_r

#Categorical data factorization
cat_vars <- c(
  "hotel", "arrival_date_month","meal", "country", "market_segment", "distribution_channel",
  "reserved_room_type", "assigned_room_type", "deposit_type",
  "customer_type", "reservation_status"
)
for (v in cat_vars) {
  if (v %in% names(hotel)) {
    hotel[[v]] <- as.factor(hotel[[v]])
  }
}

str(hotel)

# A) children: median imputation
if ("children" %in% names(hotel)) {
  hotel$children <- as.numeric(hotel$children)
  med_children <- median(hotel$children, na.rm = TRUE)
  hotel$children[is.na(hotel$children)] <- med_children
}

# B) country: replace missing/blank with "Unknown"
if ("country" %in% names(hotel)) {
  hotel$country <- as.character(hotel$country)
  hotel$country[is.na(hotel$country) | hotel$country == ""] <- "Unknown"
  hotel$country <- as.factor(hotel$country)
}

# C) agent/company: treat NA as 0 meaning "no agent/company recorded"
if ("agent" %in% names(hotel)) {
  hotel$agent <- as.numeric(hotel$agent)
  hotel$agent[is.na(hotel$agent)] <- 0
}

if ("company" %in% names(hotel)) {
  hotel$company <- as.numeric(hotel$company)
  hotel$company[is.na(hotel$company)] <- 0
}

#removing invalid raws

if (all(c("adults", "children", "babies") %in% names(hotel))) {
  hotel <- hotel %>%
    mutate(total_guests = adults + children + babies) %>%
    filter(total_guests > 0)
}

dim(hotel)

hotel <- unique(hotel)

dim(hotel)

#outlier handling

outl <- function(x, lower_q = 0.01, upper_q = 0.99) {
  qs <- quantile(x, probs = c(lower_q, upper_q), na.rm = TRUE)
  x[x < qs[1]] <- qs[1]
  x[x > qs[2]] <- qs[2]
  x
}

# Apply to adr (common outliers), and to lead_time
if ("adr" %in% names(hotel)) {
  hotel$adr <- outl(hotel$adr, 0.01, 0.99)
  hotel <- hotel %>% filter(adr >= 0)
}

if ("lead_time" %in% names(hotel)) {
  hotel$lead_time <- outl(hotel$lead_time, 0.01, 0.99)
}

#Featured engineering

# total nights
if (all(c("stays_in_weekend_nights", "stays_in_week_nights") %in% names(hotel))) {
  hotel <- hotel %>%
    mutate(total_nights = stays_in_weekend_nights + stays_in_week_nights)
}

# family flag
if (all(c("children", "babies") %in% names(hotel))) {
  hotel <- hotel %>%
    mutate(is_family = ifelse(children + babies > 0, 1, 0))
}

# value proxy
if (all(c("adr", "total_nights") %in% names(hotel))) {
  hotel <- hotel %>%
    mutate(booking_value_proxy = adr * total_nights)
}
#removing leaking columns
leakage_vars <- c("reservation_status", "reservation_status_date")

hotel <- hotel %>%
  select(-any_of(leakage_vars))

leakage_vars %in% names(hotel)

#EDA plots
# Histogram of lead_time
if ("lead_time" %in% names(hotel)) {
  p1 <- ggplot(hotel, aes(x = lead_time)) + geom_histogram(bins = 50)
  ggsave("outputs/plots/hist_lead_time.png", p1, width = 7, height = 4)
}

# Cancellation rate by market segment
if (all(c("is_canceled", "market_segment") %in% names(hotel))) {
  p2 <- hotel %>%
    group_by(market_segment) %>%
    summarise(cancel_rate = mean(is_canceled), n = n(), .groups = "drop") %>%
    ggplot(aes(x = reorder(market_segment, -cancel_rate), y = cancel_rate)) +
    geom_col() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
    labs(title = "Cancellation Rate by Market Segment",
         x = "Market Segment", y = "Cancellation Rate")
  ggsave("outputs/plots/cancel_rate_by_segment.png", p2, width = 9, height = 5)
}

#missingness table after cleaning
na_count2 <- apply(is.na(hotel), 2, sum)
na_percent2 <- na_count2 / nrow(hotel) * 100

missing_table2 <- data.frame(
  feature = names(na_count2),
  na_count = as.integer(na_count2),
  na_percent = round(as.numeric(na_percent2), 2)
)
missing_table2 <- missing_table2[order(-missing_table2$na_percent), ]
write.csv(missing_table2, "outputs/2missingness_clean.csv", row.names = FALSE)

#Train_Val_Test_Split
set.seed(42)

if (!("is_canceled" %in% names(hotel))) stop("Target 'is_canceled' not found.")

idx0 <- which(hotel$is_canceled == 0)
idx1 <- which(hotel$is_canceled == 1)

split_indices <- function(idx, train_p = 0.7, val_p = 0.15) {
  n <- length(idx)
  idx <- sample(idx, n)
  n_train <- floor(train_p * n)
  n_val <- floor(val_p * n)
  train <- idx[1:n_train]
  val <- idx[(n_train + 1):(n_train + n_val)]
  test <- idx[(n_train + n_val + 1):n]
  list(train = train, val = val, test = test)
}


s0 <- split_indices(idx0)
s1 <- split_indices(idx1)

train_idx <- sample(c(s0$train, s1$train))
val_idx   <- sample(c(s0$val, s1$val))
test_idx  <- sample(c(s0$test, s1$test))

train_df <- hotel[train_idx, ]
val_df   <- hotel[val_idx, ]
test_df  <- hotel[test_idx, ]

#For modeling
write.csv(hotel, "outputs/hotel_preprocessed_full.csv", row.names = FALSE)
write.csv(train_df, "outputs/hotel_train.csv", row.names = FALSE)
write.csv(val_df, "outputs/hotel_val.csv", row.names = FALSE)
write.csv(test_df, "outputs/hotel_test.csv", row.names = FALSE)

feature_summary <- data.frame(
  feature = names(hotel),
  data_type = sapply(hotel, function(x) class(x)[1]),
  missing_percent = sapply(hotel, function(x) round(mean(is.na(x)) * 100, 2))
)

write.csv(feature_summary, "outputs/feature_summary.csv", row.names = FALSE)

cat("All done. Check the outputs/ folder for CSVs and plots.\n")
